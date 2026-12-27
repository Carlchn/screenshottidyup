import Foundation
import ShotShelfCore

struct Shot: Identifiable, Equatable {
    let id: String
    let url: URL
    let fileName: String
    let modifiedAt: Date
    let fingerprint: FileFingerprint
    var analysis: CachedAnalysis?
    var overrideCategory: AlbumCategory?

    var autoCategory: AlbumCategory? { analysis?.category }
    var effectiveCategory: AlbumCategory? { overrideCategory ?? analysis?.category }
    var isManuallyOrganized: Bool { overrideCategory != nil }

    var analysisToken: String {
        "\(fingerprint.modifiedMilliseconds)-\(fingerprint.fileSize)"
    }

    var thumbnailCacheKey: String {
        "\(id)|\(fingerprint.modifiedMilliseconds)|\(fingerprint.fileSize)"
    }

    var width: Int? {
        guard let value = analysis?.pixelWidth, value > 0 else { return nil }
        return value
    }

    var height: Int? {
        guard let value = analysis?.pixelHeight, value > 0 else { return nil }
        return value
    }

    var dimensionsText: String {
        guard let width, let height else { return "—" }
        return "\(width) × \(height)"
    }

    var fileSizeText: String {
        UIFormat.fileSize(fingerprint.fileSize)
    }

    var formatText: String {
        let ext = url.pathExtension.uppercased()
        switch ext {
        case "JPG": return "JPEG"
        case "TIF": return "TIFF"
        default: return ext.isEmpty ? "图片" : ext
        }
    }
}

enum UIFormat {
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 HH:mm"
        return formatter
    }()

    private static let longDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日 HH:mm"
        return formatter
    }()

    private static let byteFormatter: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.includesUnit = true
        formatter.isAdaptive = true
        return formatter
    }()

    static func shortDate(_ date: Date) -> String {
        dateFormatter.string(from: date)
    }

    static func longDate(_ date: Date) -> String {
        longDateFormatter.string(from: date)
    }

    static func fileSize(_ bytes: Int64) -> String {
        byteFormatter.string(fromByteCount: bytes)
    }

    static func percent(_ confidence: Double) -> String {
        "\(Int((confidence * 100).rounded()))%"
    }
}
