import AppKit
import Foundation
import Observation
import ShotShelfCore

enum SidebarScope: Hashable, Identifiable {
    case all
    case smart(AlbumCategory)
    case custom(UUID)

    var id: String {
        switch self {
        case .all: "all"
        case .smart(let category): "smart-\(category.rawValue)"
        case .custom(let id): "custom-\(id.uuidString)"
        }
    }

    var destination: OrganizeDestination? {
        switch self {
        case .all: nil
        case .smart(let category): .smart(category)
        case .custom(let id): .custom(id)
        }
    }
}

enum OrganizeDestination: Hashable {
    case smart(AlbumCategory)
    case custom(UUID)
}

enum LibraryPhase: Equatable {
    case loading
    case ready
    case accessDenied
    case failed(String)
}

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let symbolName: String
}

struct AlbumPrompt: Identifiable, Equatable {
    enum Mode: Equatable {
        case create
        case rename(UUID)
    }

    let id = UUID()
    let mode: Mode
    let initialName: String
}

private struct InFlightAnalysis {
    let fingerprint: FileFingerprint
    let task: Task<Void, Never>
}

@MainActor
@Observable
final class LibraryModel {
    private(set) var state: LibraryState
    private(set) var shots: [Shot] = []
    private(set) var phase: LibraryPhase = .loading
    private(set) var scope: SidebarScope = .all
    var query: String = ""
    var selectedIDs: Set<String> = []
    var inspectorPresented: Bool = false
    private(set) var isScanning: Bool = false
    private(set) var inFlightCount: Int = 0
    private(set) var toast: ToastMessage?
    var albumPrompt: AlbumPrompt?
    var storageError: String?

    @ObservationIgnored private let store: LocalLibraryStore
    @ObservationIgnored private let analyzer: ImageAnalyzer
    @ObservationIgnored private let dataDirectory: URL
    @ObservationIgnored private let ephemeralSourceOverride: URL?
    @ObservationIgnored private var cache: [String: CachedAnalysis]
    @ObservationIgnored private var failedFingerprints: [String: FileFingerprint] = [:]
    @ObservationIgnored private var inFlight: [String: InFlightAnalysis] = [:]
    @ObservationIgnored private var scanGeneration = 0
    @ObservationIgnored private var watcher: DirectoryWatcher?
    @ObservationIgnored private var watcherDebounceTask: Task<Void, Never>?
    @ObservationIgnored private var cacheSaveTask: Task<Void, Never>?
    @ObservationIgnored private var toastTask: Task<Void, Never>?
    @ObservationIgnored private var started = false

    /// QA and automation hooks. Normal launches leave both arguments absent and
    /// use ~/Desktop plus Application Support.
    private static func launchArgument(_ flag: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else {
            return nil
        }
        let value = arguments[index + 1]
        return value.isEmpty ? nil : value
    }

    init() {
        let environment = ProcessInfo.processInfo.environment
        let directory: URL
        if let override = LibraryModel.launchArgument("--data-dir")
            ?? environment["SHOTSHELF_DATA_DIR"], !override.isEmpty {
            directory = URL(fileURLWithPath: override, isDirectory: true)
        } else {
            directory = LocalLibraryStore.defaultDirectoryURL()
        }
        let store = LocalLibraryStore(directoryURL: directory)
        self.store = store
        self.dataDirectory = directory
        // Six concurrent accurate Vision requests keep the first import moving.
        self.analyzer = ImageAnalyzer(limit: 6)

        if let override = LibraryModel.launchArgument("--source-dir")
            ?? environment["SHOTSHELF_SOURCE_DIR"], !override.isEmpty {
            self.ephemeralSourceOverride = URL(fileURLWithPath: override, isDirectory: true).standardizedFileURL
        } else {
            self.ephemeralSourceOverride = nil
        }

        var loadedState = LibraryState()
        var loadIssue: String?
        do {
            loadedState = try store.loadState()
        } catch {
            loadIssue = "无法读取原有的整理记录，已从空白资料库开始。原记录已备份在资料库文件夹中。"
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            if let raw = try? Data(contentsOf: store.stateURL) {
                let backupURL = directory.appendingPathComponent(
                    "library-unreadable-\(Int(Date().timeIntervalSince1970)).json"
                )
                try? raw.write(to: backupURL, options: .atomic)
            }
        }
        self.state = loadedState
        self.cache = (try? store.loadCache()) ?? [:]
        self.storageError = loadIssue
    }

    // MARK: Lifecycle and scanning

    func start() {
        guard !started else { return }
        started = true
        rescan()
        #if DEBUG
        startQAScenarioIfNeeded()
        #endif
    }

    func handleAppActivation() {
        guard started, !isScanning else { return }
        #if DEBUG
        // QA scenarios are deterministic fixtures of a single state; an
        // activation-triggered rescan would overwrite states such as denial.
        if ProcessInfo.processInfo.environment["SHOTSHELF_QA_SCENARIO"] != nil { return }
        #endif
        rescan()
    }

    func rescan(userInitiated: Bool = false) {
        scanGeneration += 1
        let generation = scanGeneration
        isScanning = true
        if shots.isEmpty {
            phase = .loading
        }
        Task { [weak self] in
            await self?.performScan(generation: generation, userInitiated: userInitiated)
        }
    }

    private func performScan(generation: Int, userInitiated: Bool) async {
        let folder = effectiveSourceURL
        let includeAll = state.settings.includeAllImages
        do {
            let discovered = try await Task.detached(priority: .userInitiated) {
                try DesktopScanner.scan(folderURL: folder, includeAllImages: includeAll)
            }.value
            guard generation == scanGeneration else { return }

            let byID = Dictionary(uniqueKeysWithValues: discovered.map { ($0.id, $0) })
            cancelAnalysesNoLongerPresent(byID: byID)
            if pruneRecordsForDeletedFiles(folder: folder, discoveredIDs: Set(byID.keys)) {
                saveState()
            }

            let newShots = discovered.map { image in
                let cached = cache[image.id]
                let isCurrent = cached?.fingerprint == image.fingerprint
                    && cached?.engineVersion == ScreenshotClassifier.currentVersion
                let validAnalysis = isCurrent ? cached : nil
                return Shot(
                    id: image.id,
                    url: image.url,
                    fileName: image.fileName,
                    modifiedAt: image.modifiedAt,
                    fingerprint: image.fingerprint,
                    analysis: validAnalysis,
                    overrideCategory: state.categoryOverrides[image.id]
                )
            }

            shots = newShots
            phase = .ready
            isScanning = false
            pruneSelection(closeWhenEmpty: true)

            // Work through OCR in the order the user is looking at the
            // library, not in raw directory order. On a first import the
            // visible, newest screenshots get their categories first while the
            // rest of the queue continues in the background.
            let visibleRank = Dictionary(
                uniqueKeysWithValues: visibleShots.enumerated().map { ($1.id, $0) }
            )
            let pending = newShots.filter { shot in
                guard shot.analysis == nil else { return false }
                if failedFingerprints[shot.id] == shot.fingerprint { return false }
                if inFlight[shot.id]?.fingerprint == shot.fingerprint { return false }
                return true
            }
            let orderedPending = pending.sorted { lhs, rhs in
                let leftRank = visibleRank[lhs.id] ?? Int.max
                let rightRank = visibleRank[rhs.id] ?? Int.max
                if leftRank != rightRank { return leftRank < rightRank }
                return lhs.modifiedAt > rhs.modifiedAt
            }
            for shot in orderedPending {
                startAnalysis(for: shot)
            }
            inFlightCount = inFlight.count

            if watcher == nil {
                configureWatcher()
            }
            if userInitiated {
                showToast("已检查 \(folder.lastPathComponent)，共 \(shots.count) 张截图", symbolName: "arrow.clockwise")
            }
        } catch {
            guard generation == scanGeneration else { return }
            isScanning = false
            watcher = nil
            watcherDebounceTask?.cancel()
            shots = []
            selectedIDs = []
            inspectorPresented = false
            phase = scanFailure(for: error, folder: folder)
        }
    }

    private func scanFailure(for error: Error, folder: URL) -> LibraryPhase {
        let nsError = error as NSError
        if nsError.domain == NSCocoaErrorDomain && nsError.code == NSFileReadNoSuchFileError {
            return .failed("找不到文件夹「\(folder.lastPathComponent)」。它可能已被移动或重命名；请选择新的来源文件夹。")
        }
        let permissionCodes = [NSFileReadNoPermissionError, 513, 642, Int(EPERM), Int(EACCES)]
        let permissionDomains = [NSCocoaErrorDomain, NSPOSIXErrorDomain]
        if permissionDomains.contains(nsError.domain), permissionCodes.contains(nsError.code) {
            return .accessDenied
        }
        let description = error.localizedDescription.lowercased()
        if description.contains("permission") || description.contains("not permitted") || description.contains("权限") {
            return .accessDenied
        }
        return .failed(error.localizedDescription)
    }

    private func configureWatcher() {
        watcher = nil
        let folder = effectiveSourceURL
        watcher = DirectoryWatcher(url: folder) { [weak self] in
            Task { @MainActor [weak self] in
                self?.handleDirectoryEvent()
            }
        }
    }

    private func handleDirectoryEvent() {
        watcherDebounceTask?.cancel()
        watcherDebounceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 750_000_000)
            guard !Task.isCancelled else { return }
            self?.rescan()
        }
    }

    // MARK: Background OCR and classification

    private func startAnalysis(for shot: Shot) {
        if let existing = inFlight[shot.id] {
            existing.task.cancel()
            inFlight.removeValue(forKey: shot.id)
        }
        let id = shot.id
        let url = shot.url
        let fingerprint = shot.fingerprint
        let task = Task { [weak self] in
            guard let self else { return }
            let result = await self.analyzer.analyze(url: url, fingerprint: fingerprint)
            let wasCancelled = Task.isCancelled
            self.finishAnalysis(
                id: id,
                fingerprint: fingerprint,
                result: result,
                wasCancelled: wasCancelled
            )
        }
        inFlight[id] = InFlightAnalysis(fingerprint: fingerprint, task: task)
        inFlightCount = inFlight.count
    }

    private func finishAnalysis(
        id: String,
        fingerprint: FileFingerprint,
        result: CachedAnalysis?,
        wasCancelled: Bool
    ) {
        guard let active = inFlight[id], active.fingerprint == fingerprint else { return }
        inFlight.removeValue(forKey: id)
        inFlightCount = inFlight.count

        if let result {
            cache[id] = result
            failedFingerprints.removeValue(forKey: id)
            if let index = shots.firstIndex(where: { $0.id == id }), shots[index].fingerprint == fingerprint {
                var updated = shots
                updated[index].analysis = result
                shots = updated
            }
            scheduleCacheSave()
        } else if !wasCancelled {
            failedFingerprints[id] = fingerprint
        }
    }

    private func cancelAnalysesNoLongerPresent(byID: [String: DiscoveredImage]) {
        let staleIDs = inFlight.compactMap { id, item -> String? in
            guard let image = byID[id], image.fingerprint == item.fingerprint else { return id }
            return nil
        }
        for id in staleIDs {
            inFlight[id]?.task.cancel()
            inFlight.removeValue(forKey: id)
        }
        inFlightCount = inFlight.count
    }

    private func scheduleCacheSave() {
        cacheSaveTask?.cancel()
        let snapshot = cache
        let store = store
        cacheSaveTask = Task {
            try? await Task.sleep(nanoseconds: 650_000_000)
            guard !Task.isCancelled else { return }
            await Task.detached(priority: .utility) {
                try? store.saveCache(snapshot)
            }.value
        }
    }

    func isAnalysisFailed(_ shot: Shot) -> Bool {
        failedFingerprints[shot.id] == shot.fingerprint
    }

    // MARK: Source and preferences

    var effectiveSourceURL: URL {
        if let ephemeralSourceOverride {
            return ephemeralSourceOverride
        }
        return URL(fileURLWithPath: state.settings.sourcePath, isDirectory: true).standardizedFileURL
    }

    var isUsingDemoSourceOverride: Bool {
        ephemeralSourceOverride != nil
    }

    var dataFolderPath: String {
        dataDirectory.path
    }

    func setIncludeAllImages(_ includeAll: Bool) {
        guard state.settings.includeAllImages != includeAll else { return }
        state.settings.includeAllImages = includeAll
        saveState()
        rescan()
    }

    func setSortOrder(_ order: ShotSortOrder) {
        guard state.settings.sortOrder != order else { return }
        state.settings.sortOrder = order
        saveState()
    }

    func setSourceFolder(_ url: URL) {
        let standardized = url.standardizedFileURL
        guard state.settings.sourcePath != standardized.path else {
            rescan(userInitiated: true)
            return
        }
        state.settings.sourcePath = standardized.path
        saveState()
        restartSource()
    }

    func restoreDefaultSourceFolder() {
        setSourceFolder(URL(fileURLWithPath: LibrarySettings.defaultSourcePath, isDirectory: true))
    }

    func chooseSourceFolder() {
        let panel = NSOpenPanel()
        panel.title = "选择截图所在的文件夹"
        panel.message = "截图册只读取这个文件夹里的图片，不会移动、重命名或修改原文件。"
        panel.prompt = "选择文件夹"
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = false
        panel.directoryURL = effectiveSourceURL
        if panel.runModal() == .OK, let url = panel.url {
            setSourceFolder(url)
        }
    }

    private func restartSource() {
        scanGeneration += 1
        for (_, item) in inFlight {
            item.task.cancel()
        }
        inFlight.removeAll()
        inFlightCount = 0
        failedFingerprints.removeAll()
        watcher = nil
        watcherDebounceTask?.cancel()
        query = ""
        selectedIDs = []
        inspectorPresented = false
        shots = []
        phase = .loading
        rescan()
    }

    func revealDataFolder() {
        try? FileManager.default.createDirectory(at: dataDirectory, withIntermediateDirectories: true)
        NSWorkspace.shared.activateFileViewerSelecting([dataDirectory])
    }

    func revealSourceFolder() {
        NSWorkspace.shared.open(effectiveSourceURL)
    }

    /// When a file has genuinely been deleted from the watched folder, forget
    /// its OCR text and album records. Files that still exist but are merely
    /// filtered out (e.g. after turning off "scan all images") keep their data.
    private func pruneRecordsForDeletedFiles(folder: URL, discoveredIDs: Set<String>) -> Bool {
        let prefix = folder.path.hasSuffix("/") ? folder.path : folder.path + "/"
        var known = Set(cache.keys)
        known.formUnion(failedFingerprints.keys)
        known.formUnion(state.categoryOverrides.keys)
        known.formUnion(state.albumMemberships.keys)

        var missing = Set<String>()
        for path in known where !discoveredIDs.contains(path) && path.hasPrefix(prefix) {
            if !FileManager.default.fileExists(atPath: path) {
                missing.insert(path)
            }
        }
        guard !missing.isEmpty else { return false }
        for path in missing {
            cache.removeValue(forKey: path)
            failedFingerprints.removeValue(forKey: path)
        }
        state.removeRecords(forShotIDs: missing)
        scheduleCacheSave()
        return true
    }

    func openPrivacySettings() {
        let modern = "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_FilesAndFolders"
        let legacy = "x-apple.systempreferences:com.apple.preference.security?Privacy_FilesAndFolders"
        if let url = URL(string: modern), NSWorkspace.shared.open(url) {
            return
        }
        if let url = URL(string: legacy), NSWorkspace.shared.open(url) {
            return
        }
        showToast("请打开 系统设置 › 隐私与安全性 › 文件与文件夹", symbolName: "gearshape")
    }

    // MARK: Library state

    private func saveState() {
        do {
            try store.saveState(state)
            storageError = nil
        } catch {
            storageError = "整理结果没有保存成功：\(error.localizedDescription)\n请检查磁盘空间或资料库文件夹权限后重试。"
        }
    }

    func dismissStorageError() {
        storageError = nil
    }

    private func syncOverrideCategories() {
        var updated = shots
        for index in updated.indices {
            updated[index].overrideCategory = state.categoryOverrides[updated[index].id]
        }
        shots = updated
    }

    func count(for sidebarScope: SidebarScope) -> Int {
        switch sidebarScope {
        case .all:
            return shots.count
        case .smart(let category):
            return shots.reduce(into: 0) { count, shot in
                if shot.effectiveCategory == category { count += 1 }
            }
        case .custom(let id):
            return shots.reduce(into: 0) { count, shot in
                if state.contains(shotID: shot.id, in: id) { count += 1 }
            }
        }
    }

    var visibleShots: [Shot] {
        let scoped: [Shot]
        switch scope {
        case .all:
            scoped = shots
        case .smart(let category):
            scoped = shots.filter { $0.effectiveCategory == category }
        case .custom(let id):
            scoped = shots.filter { state.contains(shotID: $0.id, in: id) }
        }

        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let filtered: [Shot]
        if needle.isEmpty {
            filtered = scoped
        } else {
            filtered = scoped.filter { shot in
                shot.fileName.localizedCaseInsensitiveContains(needle)
                    || (shot.analysis?.ocrText.localizedCaseInsensitiveContains(needle) ?? false)
                    || (shot.effectiveCategory?.title.localizedCaseInsensitiveContains(needle) ?? false)
            }
        }

        switch state.settings.sortOrder {
        case .newest:
            return filtered.sorted { lhs, rhs in
                if lhs.modifiedAt == rhs.modifiedAt { return lhs.fileName < rhs.fileName }
                return lhs.modifiedAt > rhs.modifiedAt
            }
        case .oldest:
            return filtered.sorted { lhs, rhs in
                if lhs.modifiedAt == rhs.modifiedAt { return lhs.fileName < rhs.fileName }
                return lhs.modifiedAt < rhs.modifiedAt
            }
        case .name:
            return filtered.sorted { $0.fileName.localizedStandardCompare($1.fileName) == .orderedAscending }
        }
    }

    var selectedShots: [Shot] {
        let visible = visibleShots
        return visible.filter { selectedIDs.contains($0.id) }
    }

    /// Builds one externally exportable item per dragged shot. The drag
    /// container decides which tiles belong to the current gesture; this
    /// resolves those identifiers against the whole library so a drag never
    /// silently drops a selected item.
    func dragItems(for ids: [String]) -> [ShotDragItem] {
        let byID = Dictionary(uniqueKeysWithValues: shots.map { ($0.id, $0) })
        return ids.compactMap { id in
            guard let shot = byID[id] else { return nil }
            return ShotDragItem(primaryID: shot.id, ids: [shot.id], fileURL: shot.url)
        }
    }

    var selectedShot: Shot? {
        selectedShots.count == 1 ? selectedShots.first : nil
    }

    var scopeTitle: String {
        switch scope {
        case .all: "全部截图"
        case .smart(let category): category.title
        case .custom(let id):
            state.customAlbums.first(where: { $0.id == id })?.name ?? "相册"
        }
    }

    var scopeSubtitle: String {
        let folderName = effectiveSourceURL.lastPathComponent
        switch scope {
        case .all:
            let sourcePhrase = folderName == "Desktop" ? "桌面截图自动汇聚于此" : "从「\(folderName)」自动汇聚"
            return "\(sourcePhrase) · 原文件留在原处"
        case .smart(let category):
            return "\(category.summary) · 可直接拖拽改放"
        case .custom:
            return "你亲手归入的截图 · 移出相册不会删除原文件"
        }
    }

    var scopeSymbolName: String {
        switch scope {
        case .all: "square.grid.2x2"
        case .smart(let category): category.symbolName
        case .custom: "rectangle.stack"
        }
    }

    var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var hasActiveSearch: Bool {
        !trimmedQuery.isEmpty
    }

    var emptySearchMessage: String {
        "没有找到包含「\(trimmedQuery)」的截图"
    }

    var albumPromptTitle: String {
        guard let albumPrompt else { return "新建相册" }
        switch albumPrompt.mode {
        case .create: return "新建相册"
        case .rename: return "重命名相册"
        }
    }

    // MARK: Selection and navigation

    func selectScope(_ newScope: SidebarScope) {
        if newScope == scope {
            if !query.isEmpty {
                query = ""
                pruneSelection(closeWhenEmpty: false)
            }
            return
        }
        scope = newScope
        query = ""
        selectedIDs = []
        inspectorPresented = false
    }

    func select(shotID: String, extending: Bool) {
        if extending {
            if selectedIDs.contains(shotID) {
                selectedIDs.remove(shotID)
            } else {
                selectedIDs.insert(shotID)
            }
        } else if selectedIDs == [shotID] {
            // Clicking the only selected tile again cancels the selection.
            selectedIDs.removeAll()
        } else {
            selectedIDs = [shotID]
        }
        if selectedIDs.isEmpty {
            inspectorPresented = false
        } else if !inspectorPresented {
            inspectorPresented = true
        }
    }

    func toggleSelection(shotID: String) {
        if selectedIDs.contains(shotID) {
            selectedIDs.remove(shotID)
        } else {
            selectedIDs.insert(shotID)
        }
    }

    func clearSelection() {
        selectedIDs = []
        inspectorPresented = false
    }

    func pruneSelection(closeWhenEmpty: Bool) {
        let visibleIDs = Set(visibleShots.map(\.id))
        let remaining = selectedIDs.intersection(visibleIDs)
        if remaining != selectedIDs {
            selectedIDs = remaining
        }
        if closeWhenEmpty, selectedIDs.isEmpty {
            inspectorPresented = false
        }
    }

    // MARK: Organising

    func organize(ids: Set<String>, to destination: OrganizeDestination) {
        guard !ids.isEmpty else { return }
        switch destination {
        case .smart(let category):
            organizeToSmart(ids: ids, category: category)
        case .custom(let albumID):
            addToCustom(ids: ids, albumID: albumID)
        }
    }

    func organizeSelection(to destination: OrganizeDestination) {
        organize(ids: selectedIDs, to: destination)
    }

    private func organizeToSmart(ids: Set<String>, category: AlbumCategory) {
        var changed = false
        for id in ids {
            guard let shot = shots.first(where: { $0.id == id }) else { continue }
            if shot.overrideCategory == category {
                continue
            }
            if shot.autoCategory == category {
                if shot.overrideCategory != nil {
                    state.restoreAutomaticCategory(for: id)
                    changed = true
                }
                continue
            }
            state.setCategory(category, for: id)
            changed = true
        }
        guard changed else {
            showToast("已经在「\(category.title)」里了", symbolName: "checkmark.circle")
            return
        }
        syncOverrideCategories()
        saveState()
        pruneSelection(closeWhenEmpty: true)
        showToast("已归入「\(category.title)」", symbolName: "checkmark.circle.fill")
    }

    private func addToCustom(ids: Set<String>, albumID: UUID) {
        guard let album = state.customAlbums.first(where: { $0.id == albumID }) else { return }
        let knownIDs = Set(shots.map(\.id))
        var changed = false
        for id in ids where knownIDs.contains(id) {
            if !state.contains(shotID: id, in: albumID) {
                state.add(shotID: id, to: albumID)
                changed = true
            }
        }
        guard changed else {
            showToast("已经在「\(album.name)」里了", symbolName: "checkmark.circle")
            return
        }
        saveState()
        pruneSelection(closeWhenEmpty: false)
        showToast("已加入「\(album.name)」", symbolName: "rectangle.stack.fill")
    }

    func removeFromCustomAlbum(ids: Set<String>, albumID: UUID) {
        guard let album = state.customAlbums.first(where: { $0.id == albumID }) else { return }
        var changed = false
        for id in ids {
            if state.contains(shotID: id, in: albumID) {
                state.remove(shotID: id, from: albumID)
                changed = true
            }
        }
        guard changed else { return }
        saveState()
        pruneSelection(closeWhenEmpty: true)
        showToast("已从「\(album.name)」移除，原文件仍在原处", symbolName: "rectangle.stack.badge.minus")
    }

    func removeSelectionFromCurrentCustomAlbum() {
        guard case .custom(let albumID) = scope else { return }
        removeFromCustomAlbum(ids: selectedIDs, albumID: albumID)
    }

    func restoreAutomatic(ids: Set<String>) {
        var changed = false
        for id in ids where state.categoryOverrides[id] != nil {
            state.restoreAutomaticCategory(for: id)
            changed = true
        }
        guard changed else { return }
        syncOverrideCategories()
        saveState()
        pruneSelection(closeWhenEmpty: true)
        showToast("已恢复自动分类", symbolName: "arrow.uturn.backward.circle.fill")
    }

    func restoreAutomaticForSelection() {
        restoreAutomatic(ids: selectedIDs)
    }

    // MARK: Custom album editor

    func beginCreatingAlbum() {
        albumPrompt = AlbumPrompt(mode: .create, initialName: "")
    }

    func beginRenamingAlbum(_ album: UserAlbum) {
        albumPrompt = AlbumPrompt(mode: .rename(album.id), initialName: album.name)
    }

    func albumNameIssue(_ rawName: String, excluding albumID: UUID? = nil) -> AlbumNameIssue? {
        state.issue(for: rawName, excluding: albumID)
    }

    /// Returns a displayable validation message, or nil after a successful save.
    @discardableResult
    func submitAlbumPrompt(name rawName: String) -> String? {
        guard let prompt = albumPrompt else { return nil }
        let trimmed = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        switch prompt.mode {
        case .create:
            if let issue = state.issue(for: trimmed) { return issue.message }
        case .rename(let id):
            if let issue = state.issue(for: trimmed, excluding: id) { return issue.message }
        }

        do {
            switch prompt.mode {
            case .create:
                let album = try state.createAlbum(named: trimmed)
                saveState()
                scope = .custom(album.id)
                query = ""
                selectedIDs = []
                inspectorPresented = false
            case .rename(let id):
                try state.renameAlbum(id: id, to: trimmed)
                saveState()
            }
            albumPrompt = nil
            return nil
        } catch let issue as AlbumNameIssue {
            return issue.message
        } catch {
            return error.localizedDescription
        }
    }

    func cancelAlbumPrompt() {
        albumPrompt = nil
    }

    func deleteCustomAlbum(_ album: UserAlbum) {
        state.deleteAlbum(id: album.id)
        if scope == .custom(album.id) {
            scope = .all
            query = ""
        }
        saveState()
        pruneSelection(closeWhenEmpty: true)
        showToast("已删除相册「\(album.name)」，截图仍在原处", symbolName: "trash")
    }

    // MARK: File hand-off and transient feedback

    func revealInFinder(ids: Set<String>) {
        let urls = shots.filter { ids.contains($0.id) }.map(\.url)
        guard !urls.isEmpty else { return }
        NSWorkspace.shared.activateFileViewerSelecting(urls)
    }

    func revealSelectionInFinder() {
        revealInFinder(ids: selectedIDs)
    }

    func openShot(id: String) {
        guard let shot = shots.first(where: { $0.id == id }) else { return }
        NSWorkspace.shared.open(shot.url)
    }

    func copyOCRText(_ text: String) {
        guard !text.isEmpty else {
            showToast("这张截图里没有识别到文字", symbolName: "text.viewfinder")
            return
        }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        showToast("已复制识别到的文字", symbolName: "doc.on.doc.fill")
    }

    func showToast(_ text: String, symbolName: String) {
        let message = ToastMessage(text: text, symbolName: symbolName)
        toast = message
        toastTask?.cancel()
        toastTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            guard !Task.isCancelled else { return }
            if self?.toast?.id == message.id {
                self?.toast = nil
            }
        }
    }

    #if DEBUG
    // MARK: Deterministic QA scenarios
    //
    // These run only in debug builds when SHOTSHELF_QA_SCENARIO is present in
    // the environment. They drive the same model methods the views use, so each
    // interactive state can be inspected without OS-level input automation.

    private func startQAScenarioIfNeeded() {
        guard let scenario = ProcessInfo.processInfo.environment["SHOTSHELF_QA_SCENARIO"],
              !scenario.isEmpty else { return }
        Task { [weak self] in
            guard let self else { return }
            await self.waitForQAAnalysis()
            await self.runQAScenario(scenario)
        }
    }

    private func waitForQAAnalysis() async {
        for _ in 0..<140 {
            if phase == .ready, inFlightCount == 0, !isScanning {
                return
            }
            try? await Task.sleep(nanoseconds: 150_000_000)
        }
    }

    private func qaPause(_ milliseconds: UInt64 = 260) async {
        try? await Task.sleep(nanoseconds: milliseconds * 1_000_000)
    }

    private func runQAScenario(_ scenario: String) async {
        switch scenario {
        case "smart-chat":
            selectScope(.smart(.chat))
            await qaPause()
            if let first = visibleShots.first {
                select(shotID: first.id, extending: false)
            }

        case "search":
            query = "微信"
            await qaPause()
            if let first = visibleShots.first {
                select(shotID: first.id, extending: false)
            }

        case "search-empty":
            query = "不存在的关键词"

        case "album-sheet":
            beginCreatingAlbum()

        case "custom":
            beginCreatingAlbum()
            _ = submitAlbumPrompt(name: "项目参考")
            guard case .custom(let albumID) = scope else { return }
            await qaPause()
            selectScope(.all)
            await qaPause()
            let ids = Set(visibleShots.prefix(3).map(\.id))
            organize(ids: ids, to: .custom(albumID))
            await qaPause()
            selectScope(.custom(albumID))
            await qaPause()
            if let first = visibleShots.first {
                select(shotID: first.id, extending: false)
            }

        case "custom-empty":
            beginCreatingAlbum()
            _ = submitAlbumPrompt(name: "项目参考")

        case "smart-move":
            selectScope(.smart(.work))
            await qaPause()
            guard let candidate = visibleShots.first else { return }
            organize(ids: [candidate.id], to: .smart(.chat))
            await qaPause()
            selectScope(.smart(.chat))
            await qaPause()
            if let moved = visibleShots.first(where: { $0.id == candidate.id }) {
                select(shotID: moved.id, extending: false)
            }

        case "multi":
            selectScope(.all)
            await qaPause()
            selectedIDs = Set(visibleShots.prefix(2).map(\.id))
            inspectorPresented = true

        case "toast":
            selectScope(.smart(.work))
            await qaPause(3_000)
            guard let candidate = visibleShots.first else { return }
            organize(ids: [candidate.id], to: .smart(.chat))

        case "permission":
            shots = []
            selectedIDs = []
            inspectorPresented = false
            phase = .accessDenied

        case "settings":
            await qaPause(400)
            NotificationCenter.default.post(name: .qaOpenSettings, object: nil)

        default:
            break
        }
    }
    #endif
}
