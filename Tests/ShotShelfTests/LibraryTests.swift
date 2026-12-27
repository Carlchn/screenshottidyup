import XCTest
import ShotShelfCore

final class LibraryStateTests: XCTestCase {
    func testCreateAlbumsValidatesNames() throws {
        var state = LibraryState()
        let album = try state.createAlbum(named: "  项目 A  ")
        XCTAssertEqual(album.name, "项目 A")
        XCTAssertThrowsError(try state.createAlbum(named: "   ")) { error in
            XCTAssertEqual(error as? AlbumNameIssue, .empty)
        }
        XCTAssertThrowsError(try state.createAlbum(named: "项目 a")) { error in
            XCTAssertEqual(error as? AlbumNameIssue, .duplicate)
        }
        XCTAssertThrowsError(try state.createAlbum(named: String(repeating: "长", count: 25))) { error in
            XCTAssertEqual(error as? AlbumNameIssue, .tooLong)
        }
    }

    func testRenameValidatesButAllowsOwnName() throws {
        var state = LibraryState()
        let album = try state.createAlbum(named: "工作")
        let other = try state.createAlbum(named: "生活")
        XCTAssertNoThrow(try state.renameAlbum(id: album.id, to: "工作"))
        XCTAssertThrowsError(try state.renameAlbum(id: album.id, to: "生活")) { error in
            XCTAssertEqual(error as? AlbumNameIssue, .duplicate)
        }
        try state.renameAlbum(id: other.id, to: "周末")
        XCTAssertTrue(state.customAlbums.contains { $0.id == other.id && $0.name == "周末" })
    }

    func testSmartCategoryOverrideAndRestore() {
        var state = LibraryState()
        let id = "/Users/example/Desktop/screenshot.png"
        state.setCategory(.chat, for: id)
        XCTAssertEqual(state.override(for: id), .chat)
        state.restoreAutomaticCategory(for: id)
        XCTAssertNil(state.override(for: id))
    }

    func testCustomMembershipIsAdditiveAndIdempotent() throws {
        var state = LibraryState()
        let a = try state.createAlbum(named: "A")
        let b = try state.createAlbum(named: "B")
        let shot = "/tmp/截屏 1.png"
        state.add(shotID: shot, to: a.id)
        state.add(shotID: shot, to: a.id)
        state.add(shotID: shot, to: b.id)
        XCTAssertEqual(state.albumMemberships[shot]?.count, 2)
        XCTAssertTrue(state.contains(shotID: shot, in: a.id))
        XCTAssertTrue(state.contains(shotID: shot, in: b.id))

        state.remove(shotID: shot, from: a.id)
        XCTAssertFalse(state.contains(shotID: shot, in: a.id))
        XCTAssertTrue(state.contains(shotID: shot, in: b.id))
    }

    func testDeletingAlbumNeverDeletesShotsOrOtherMemberships() throws {
        var state = LibraryState()
        let a = try state.createAlbum(named: "A")
        let b = try state.createAlbum(named: "B")
        let shot = "/tmp/截屏 2.png"
        state.add(shotID: shot, to: a.id)
        state.add(shotID: shot, to: b.id)
        state.deleteAlbum(id: a.id)
        XCTAssertFalse(state.customAlbums.contains { $0.id == a.id })
        XCTAssertTrue(state.contains(shotID: shot, in: b.id))
        XCTAssertFalse(state.contains(shotID: shot, in: a.id))

        state.deleteAlbum(id: b.id)
        XCTAssertNil(state.albumMemberships[shot])
    }

    func testAddingToUnknownAlbumIsIgnored() {
        var state = LibraryState()
        state.add(shotID: "/tmp/a.png", to: UUID())
        XCTAssertTrue(state.albumMemberships.isEmpty)
    }

    func testPruneMissingFiles() throws {
        var state = LibraryState()
        let album = try state.createAlbum(named: "A")
        state.add(shotID: "/tmp/a.png", to: album.id)
        state.add(shotID: "/tmp/b.png", to: album.id)
        state.setCategory(.web, for: "/tmp/a.png")
        state.setCategory(.work, for: "/tmp/b.png")
        state.pruneMissingFiles(keeping: ["/tmp/a.png"])
        XCTAssertNotNil(state.albumMemberships["/tmp/a.png"])
        XCTAssertNil(state.albumMemberships["/tmp/b.png"])
        XCTAssertEqual(state.categoryOverrides["/tmp/a.png"], .web)
        XCTAssertNil(state.categoryOverrides["/tmp/b.png"])
    }

    func testRemovingRecordsForDeletedFiles() throws {
        var state = LibraryState()
        let album = try state.createAlbum(named: "A")
        let kept = "/tmp/a.png"
        let deleted = "/tmp/deleted.png"
        state.add(shotID: kept, to: album.id)
        state.add(shotID: deleted, to: album.id)
        state.setCategory(.web, for: kept)
        state.setCategory(.code, for: deleted)
        state.removeRecords(forShotIDs: [deleted])
        XCTAssertEqual(state.categoryOverrides[kept], .web)
        XCTAssertNil(state.categoryOverrides[deleted])
        XCTAssertTrue(state.contains(shotID: kept, in: album.id))
        XCTAssertNil(state.albumMemberships[deleted])
        XCTAssertEqual(state.customAlbums.count, 1)
    }
}

final class PersistenceTests: XCTestCase {
    private func makeTemporaryStore() -> (LocalLibraryStore, URL) {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("ShotShelfTests-\(UUID().uuidString)", isDirectory: true)
        return (LocalLibraryStore(directoryURL: url), url)
    }

    func testStateRoundTripKeepsOrganisationAndSettings() throws {
        let (store, directory) = makeTemporaryStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        var state = LibraryState()
        let album = try state.createAlbum(named: "灵感")
        let shotID = "/Users/example/Desktop/Screenshot 2026-03-06.png"
        state.add(shotID: shotID, to: album.id)
        state.setCategory(.design, for: shotID)
        state.settings.includeAllImages = true
        state.settings.sortOrder = .oldest

        try store.saveState(state)
        let loaded = try store.loadState()
        XCTAssertEqual(loaded, state)
        XCTAssertEqual(loaded.customAlbums.first?.name, "灵感")
        XCTAssertEqual(loaded.categoryOverrides[shotID], .design)
        XCTAssertEqual(loaded.settings.sortOrder, .oldest)
        XCTAssertTrue(loaded.settings.includeAllImages)
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.stateURL.path) == false)
    }

    func testCacheRoundTripAndBounds() throws {
        let (store, directory) = makeTemporaryStore()
        defer { try? FileManager.default.removeItem(at: directory) }

        let fingerprint = FileFingerprint(modifiedMilliseconds: 1_700_000_000_123, fileSize: 42_000)
        let analysis = CachedAnalysis(
            fingerprint: fingerprint,
            pixelWidth: 2560,
            pixelHeight: 1440,
            category: .code,
            confidence: 0.88,
            reason: "命中「import」",
            ocrText: "import Foundation"
        )
        let cache = ["/tmp/shot.png": analysis]
        try store.saveCache(cache)
        let loaded = try store.loadCache()
        XCTAssertEqual(loaded, cache)
    }

    func testMissingStateStartsEmpty() throws {
        let (store, directory) = makeTemporaryStore()
        defer { try? FileManager.default.removeItem(at: directory) }
        let state = try store.loadState()
        XCTAssertTrue(state.customAlbums.isEmpty)
        XCTAssertTrue(state.categoryOverrides.isEmpty)
        XCTAssertEqual(state.settings.sortOrder, .newest)
        XCTAssertEqual(state.settings.sourcePath, LibrarySettings.defaultSourcePath)
    }
}

final class ImageDiscoveryTests: XCTestCase {
    func testScreenshotNames() {
        XCTAssertTrue(ImageDiscovery.looksLikeScreenshot(fileName: "截屏2026-03-06 23.42.42.png"))
        XCTAssertTrue(ImageDiscovery.looksLikeScreenshot(fileName: "Screen Shot 2026-03-06 at 10.00.00.png"))
        XCTAssertTrue(ImageDiscovery.looksLikeScreenshot(fileName: "CleanShot 2026-03-06.png"))
        XCTAssertTrue(ImageDiscovery.looksLikeScreenshot(fileName: "微信截图_20260306.png"))
        XCTAssertFalse(ImageDiscovery.looksLikeScreenshot(fileName: "过程性材料8.png"))
        XCTAssertFalse(ImageDiscovery.looksLikeScreenshot(fileName: "holiday.jpg"))
    }

    func testSupportedImageExtensions() {
        XCTAssertTrue(ImageDiscovery.isSupportedImage(fileName: "a.PNG"))
        XCTAssertTrue(ImageDiscovery.isSupportedImage(fileName: "a.heic"))
        XCTAssertTrue(ImageDiscovery.isSupportedImage(fileName: "a.webp"))
        XCTAssertFalse(ImageDiscovery.isSupportedImage(fileName: "notes.pdf"))
        XCTAssertFalse(ImageDiscovery.isSupportedImage(fileName: "movie.mov"))
    }

    func testCandidateFiltering() {
        XCTAssertTrue(ImageDiscovery.isCandidate(fileName: "截屏 1.png", includeAllImages: false))
        XCTAssertFalse(ImageDiscovery.isCandidate(fileName: "moodboard.png", includeAllImages: false))
        XCTAssertTrue(ImageDiscovery.isCandidate(fileName: "moodboard.png", includeAllImages: true))
        XCTAssertFalse(ImageDiscovery.isCandidate(fileName: "moodboard.pdf", includeAllImages: true))
    }

    func testScannerReadsMetadataWithoutChangingFiles() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ShotShelfScan-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let screenshot = directory.appendingPathComponent("截屏2026-03-06.png")
        let otherImage = directory.appendingPathComponent("moodboard.png")
        let otherFile = directory.appendingPathComponent("notes.txt")
        let pngBytes = Data([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])
        try pngBytes.write(to: screenshot)
        try pngBytes.write(to: otherImage)
        try Data("hello".utf8).write(to: otherFile)

        let before = try Data(contentsOf: screenshot)
        let result = try DesktopScanner.scan(folderURL: directory, includeAllImages: false)
        XCTAssertEqual(result.map(\.fileName), ["截屏2026-03-06.png"])
        XCTAssertEqual(result.first?.fingerprint.fileSize, Int64(pngBytes.count))
        XCTAssertEqual(try Data(contentsOf: screenshot), before)

        let all = try DesktopScanner.scan(folderURL: directory, includeAllImages: true)
        XCTAssertEqual(Set(all.map(\.fileName)), ["截屏2026-03-06.png", "moodboard.png"])
    }
}
