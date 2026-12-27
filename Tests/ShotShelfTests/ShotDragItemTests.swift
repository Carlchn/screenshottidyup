import CoreTransferable
import Foundation
import UniformTypeIdentifiers
import XCTest
import ShotShelfCore

final class ShotDragItemTests: XCTestCase {
    /// `NSItemProvider` delivers its callbacks on a background queue. A boxed
    /// reference lets the completion handlers hand results back without
    /// mutating captured local variables from concurrent code.
    private final class LoadBox: @unchecked Sendable {
        var item: ShotDragItem?
        var error: Error?
        var url: URL?
        var data: Data?
        var loadError: Error?
    }

    private func makeTemporaryImage(_ bytes: Data, name: String = "sample.png") throws -> URL {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ShotShelfDragTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent(name)
        try bytes.write(to: url, options: .atomic)
        return url
    }

    private func loadFile(
        from provider: NSItemProvider,
        type: UTType = .image
    ) throws -> (url: URL, data: Data) {
        let finished = expectation(description: "load file representation")
        let box = LoadBox()

        provider.loadFileRepresentation(forTypeIdentifier: type.identifier) { url, error in
            box.url = url
            box.loadError = error
            if let url {
                box.data = try? Data(contentsOf: url)
            }
            finished.fulfill()
        }

        wait(for: [finished], timeout: 10)
        if let loadError = box.loadError { throw loadError }
        let url = try XCTUnwrap(box.url)
        return (url, try XCTUnwrap(box.data))
    }

    /// The internal drop destination decodes the same item that was dragged,
    /// including every shot id a multi-shot fallback payload carries.
    func testInternalPayloadRoundTripsThroughItemProvider() throws {
        let source = try makeTemporaryImage(Data("internal-reference".utf8))
        defer { try? FileManager.default.removeItem(at: source.deletingLastPathComponent()) }

        let item = ShotDragItem(
            primaryID: "shot-one",
            ids: ["shot-one", "shot-two"],
            fileURL: source
        )
        let provider = NSItemProvider()
        provider.register(item)

        XCTAssertTrue(provider.registeredTypeIdentifiers.contains(UTType.shotShelfReference.identifier))
        XCTAssertTrue(provider.registeredTypeIdentifiers.contains(UTType.image.identifier))

        let finished = expectation(description: "decode internal item")
        let box = LoadBox()
        _ = provider.loadTransferable(type: ShotDragItem.self) { result in
            switch result {
            case .success(let item): box.item = item
            case .failure(let error): box.error = error
            }
            finished.fulfill()
        }
        wait(for: [finished], timeout: 10)
        if let error = box.error { throw error }

        let roundTripped = try XCTUnwrap(box.item)
        XCTAssertEqual(roundTripped.id, "shot-one")
        XCTAssertEqual(roundTripped.ids, ["shot-one", "shot-two"])
        XCTAssertEqual(roundTripped.filePath, source.path)
        XCTAssertEqual(roundTripped.fileName, "sample.png")
    }

    /// The external representation is the image file, but loading it hands the
    /// receiver a separate copy. The original stays byte- and timestamp-identical.
    func testExternalFileRepresentationIsACopyOfTheUntouchedOriginal() throws {
        let originalBytes = Data("original screenshot bytes".utf8)
        let source = try makeTemporaryImage(originalBytes)
        defer { try? FileManager.default.removeItem(at: source.deletingLastPathComponent()) }
        let modifiedAt = try XCTUnwrap(
            FileManager.default.attributesOfItem(atPath: source.path)[.modificationDate] as? Date
        )

        let item = ShotDragItem(primaryID: "shot-one", ids: ["shot-one"], fileURL: source)
        let provider = NSItemProvider()
        provider.register(item)
        XCTAssertEqual(provider.suggestedName, "sample.png")

        let loaded = try loadFile(from: provider)
        XCTAssertNotEqual(
            loaded.url.standardizedFileURL,
            source.standardizedFileURL,
            "The receiver must get its own copy, not the original file URL."
        )
        XCTAssertEqual(loaded.data, originalBytes)
        XCTAssertTrue(loaded.url.pathExtension.lowercased() == "png")

        XCTAssertEqual(try Data(contentsOf: source), originalBytes)
        let sourceModifiedAt = try XCTUnwrap(
            FileManager.default.attributesOfItem(atPath: source.path)[.modificationDate] as? Date
        )
        XCTAssertEqual(sourceModifiedAt, modifiedAt)
    }

    /// Each item in a multi-file drag must export its own file. SwiftUI's drag
    /// container creates one item provider per returned ShotDragItem.
    func testEachSelectedItemOffersItsOwnImageFile() throws {
        let first = try makeTemporaryImage(Data("first".utf8), name: "first.png")
        let second = try makeTemporaryImage(Data("second".utf8), name: "second.png")
        defer {
            try? FileManager.default.removeItem(at: first.deletingLastPathComponent())
            try? FileManager.default.removeItem(at: second.deletingLastPathComponent())
        }

        let items = [
            ShotDragItem(primaryID: "first", ids: ["first"], fileURL: first),
            ShotDragItem(primaryID: "second", ids: ["second"], fileURL: second)
        ]
        let providers = items.map { item -> NSItemProvider in
            let provider = NSItemProvider()
            provider.register(item)
            return provider
        }

        for (index, provider) in providers.enumerated() {
            let loaded = try loadFile(from: provider)
            XCTAssertNotEqual(loaded.url.standardizedFileURL, items[index].fileURL.standardizedFileURL)
            XCTAssertEqual(loaded.url.lastPathComponent, items[index].fileName)
            XCTAssertEqual(loaded.data, try Data(contentsOf: items[index].fileURL))
        }
        XCTAssertEqual(providers.map(\.suggestedName), ["first.png", "second.png"])
    }
}
