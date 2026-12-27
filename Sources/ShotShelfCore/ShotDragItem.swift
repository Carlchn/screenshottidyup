import CoreTransferable
import Foundation
import UniformTypeIdentifiers

extension UTType {
    public static let shotShelfReference = UTType(exportedAs: "com.carl.shotshelf.shot-reference")
}

/// One dragged screenshot.
///
/// Inside the app, the JSON representation carries every shot the drag should
/// organise. Outside the app, the same value offers the screenshot as a
/// read-only file representation. `allowAccessingOriginalFile: false` asks the
/// system to hand the receiving app a copy: the original stays exactly where
/// it is and is never writable through this drag.
public struct ShotDragItem: Codable, Transferable, Identifiable, Sendable {
    public let id: String
    public let ids: [String]
    public let filePath: String
    public let fileName: String

    public init(primaryID: String, ids: [String], fileURL: URL) {
        self.id = primaryID
        self.ids = ids
        self.filePath = fileURL.path
        self.fileName = fileURL.lastPathComponent
    }

    public var fileURL: URL {
        URL(fileURLWithPath: filePath)
    }

    public static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .shotShelfReference)

        FileRepresentation(
            exportedContentType: .image,
            shouldAllowToOpenInPlace: false
        ) { item in
            let url = item.fileURL
            guard FileManager.default.fileExists(atPath: url.path) else {
                throw CocoaError(.fileNoSuchFile)
            }
            return SentTransferredFile(url, allowAccessingOriginalFile: false)
        }
        .suggestedFileName { $0.fileName }
    }
}
