import Foundation

public enum AlbumNameIssue: Error, Equatable, Sendable {
    case empty
    case tooLong
    case duplicate

    public var message: String {
        switch self {
        case .empty: "给相册起个名字。"
        case .tooLong: "相册名称最多 24 个字。"
        case .duplicate: "已经有同名相册了，换一个名字。"
        }
    }
}

public enum ShotSortOrder: String, CaseIterable, Codable, Sendable, Identifiable {
    case newest
    case oldest
    case name

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .newest: "最新截图优先"
        case .oldest: "最早截图优先"
        case .name: "按文件名"
        }
    }

    public var symbolName: String {
        switch self {
        case .newest: "arrow.down"
        case .oldest: "arrow.up"
        case .name: "textformat.abc"
        }
    }
}

public struct UserAlbum: Identifiable, Codable, Equatable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public let createdAt: Date

    public init(id: UUID = UUID(), name: String, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
    }
}

public struct LibrarySettings: Codable, Equatable, Sendable {
    public var sourcePath: String
    public var includeAllImages: Bool
    public var sortOrder: ShotSortOrder

    public init(
        sourcePath: String = LibrarySettings.defaultSourcePath,
        includeAllImages: Bool = false,
        sortOrder: ShotSortOrder = .newest
    ) {
        self.sourcePath = sourcePath
        self.includeAllImages = includeAllImages
        self.sortOrder = sortOrder
    }

    public static var defaultSourcePath: String {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Desktop", isDirectory: true)
            .path
    }

    enum CodingKeys: String, CodingKey {
        case sourcePath
        case includeAllImages
        case sortOrder
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        sourcePath = try container.decodeIfPresent(String.self, forKey: .sourcePath) ?? LibrarySettings.defaultSourcePath
        includeAllImages = try container.decodeIfPresent(Bool.self, forKey: .includeAllImages) ?? false
        sortOrder = try container.decodeIfPresent(ShotSortOrder.self, forKey: .sortOrder) ?? .newest
    }
}

/// Everything the app remembers. No image bytes and no file locations other than
/// the source-folder setting live here; image identity is the original file path.
public struct LibraryState: Codable, Equatable, Sendable {
    public var customAlbums: [UserAlbum]
    public var categoryOverrides: [String: AlbumCategory]
    public var albumMemberships: [String: [UUID]]
    public var settings: LibrarySettings

    public init(
        customAlbums: [UserAlbum] = [],
        categoryOverrides: [String: AlbumCategory] = [:],
        albumMemberships: [String: [UUID]] = [:],
        settings: LibrarySettings = LibrarySettings()
    ) {
        self.customAlbums = customAlbums
        self.categoryOverrides = categoryOverrides
        self.albumMemberships = albumMemberships
        self.settings = settings
    }

    enum CodingKeys: String, CodingKey {
        case customAlbums
        case categoryOverrides
        case albumMemberships
        case settings
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        customAlbums = try container.decodeIfPresent([UserAlbum].self, forKey: .customAlbums) ?? []
        categoryOverrides = try container.decodeIfPresent([String: AlbumCategory].self, forKey: .categoryOverrides) ?? [:]
        albumMemberships = try container.decodeIfPresent([String: [UUID]].self, forKey: .albumMemberships) ?? [:]
        settings = try container.decodeIfPresent(LibrarySettings.self, forKey: .settings) ?? LibrarySettings()
    }

    // MARK: Smart albums

    public mutating func setCategory(_ category: AlbumCategory, for shotID: String) {
        categoryOverrides[shotID] = category
    }

    public mutating func restoreAutomaticCategory(for shotID: String) {
        categoryOverrides.removeValue(forKey: shotID)
    }

    public func override(for shotID: String) -> AlbumCategory? {
        categoryOverrides[shotID]
    }

    // MARK: Custom albums

    public func issue(for rawName: String, excluding albumID: UUID? = nil) -> AlbumNameIssue? {
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty { return .empty }
        if name.count > 24 { return .tooLong }
        let lowered = name.lowercased()
        let duplicate = customAlbums.contains {
            $0.id != albumID && $0.name.lowercased() == lowered
        }
        return duplicate ? .duplicate : nil
    }

    @discardableResult
    public mutating func createAlbum(named rawName: String) throws -> UserAlbum {
        if let issue = issue(for: rawName) { throw issue }
        let album = UserAlbum(name: rawName.trimmingCharacters(in: .whitespacesAndNewlines))
        customAlbums.append(album)
        return album
    }

    public mutating func renameAlbum(id: UUID, to rawName: String) throws {
        guard let index = customAlbums.firstIndex(where: { $0.id == id }) else { return }
        if let issue = issue(for: rawName, excluding: id) { throw issue }
        customAlbums[index].name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public mutating func deleteAlbum(id: UUID) {
        customAlbums.removeAll { $0.id == id }
        for shotID in Array(albumMemberships.keys) {
            albumMemberships[shotID]?.removeAll { $0 == id }
            if albumMemberships[shotID]?.isEmpty == true {
                albumMemberships.removeValue(forKey: shotID)
            }
        }
    }

    public func contains(shotID: String, in albumID: UUID) -> Bool {
        albumMemberships[shotID]?.contains(albumID) ?? false
    }

    public mutating func add(shotID: String, to albumID: UUID) {
        guard customAlbums.contains(where: { $0.id == albumID }) else { return }
        var albums = albumMemberships[shotID] ?? []
        if !albums.contains(albumID) {
            albums.append(albumID)
            albumMemberships[shotID] = albums
        }
    }

    public mutating func remove(shotID: String, from albumID: UUID) {
        albumMemberships[shotID]?.removeAll { $0 == albumID }
        if albumMemberships[shotID]?.isEmpty == true {
            albumMemberships.removeValue(forKey: shotID)
        }
    }

    /// Drops membership and override keys for files that no longer exist, to keep
    /// the local library compact. Membership keys for a missing file are removed
    /// only when `pruneMissingFiles` is called with the current complete ID set.
    public mutating func pruneMissingFiles(keeping shotIDs: Set<String>) {
        categoryOverrides = categoryOverrides.filter { shotIDs.contains($0.key) }
        albumMemberships = albumMemberships.filter { shotIDs.contains($0.key) }
    }

    /// Removes organization records for specific files that no longer exist.
    public mutating func removeRecords(forShotIDs shotIDs: Set<String>) {
        guard !shotIDs.isEmpty else { return }
        for shotID in shotIDs {
            categoryOverrides.removeValue(forKey: shotID)
            albumMemberships.removeValue(forKey: shotID)
        }
    }
}
