import Foundation

/// The single primary smart album a screenshot lands in.
public enum AlbumCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case work
    case chat
    case web
    case design
    case code
    case life
    case other

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .work: "工作资料"
        case .chat: "聊天沟通"
        case .web: "网页参考"
        case .design: "设计灵感"
        case .code: "代码开发"
        case .life: "生活记录"
        case .other: "待整理"
        }
    }

    public var summary: String {
        switch self {
        case .work: "文档、会议、表格与工作材料"
        case .chat: "对话、群聊与消息截图"
        case .web: "网页、文章与浏览记录"
        case .design: "视觉参考、画布与灵感"
        case .code: "代码、终端与开发工具"
        case .life: "地图、购物与生活记录"
        case .other: "线索不足，等待你亲手归类"
        }
    }

    public var symbolName: String {
        switch self {
        case .work: "doc.text"
        case .chat: "bubble.left.and.bubble.right"
        case .web: "globe"
        case .design: "paintpalette"
        case .code: "chevron.left.forwardslash.chevron.right"
        case .life: "sun.horizon"
        case .other: "tray"
        }
    }

    /// UI colour token, kept as hex in the core so it can be tested and documented.
    public var tintHex: String {
        switch self {
        case .work: "#3D6F9E"
        case .chat: "#3C8B79"
        case .web: "#A8792B"
        case .design: "#A85C82"
        case .code: "#6D62A3"
        case .life: "#B2634D"
        case .other: "#6B7680"
        }
    }

    /// Order used in every smart-album list.
    public static var smartOrder: [AlbumCategory] {
        [.work, .chat, .web, .design, .code, .life, .other]
    }
}

public struct FileFingerprint: Codable, Equatable, Hashable, Sendable {
    public var modifiedMilliseconds: Int64
    public var fileSize: Int64

    public init(modifiedMilliseconds: Int64, fileSize: Int64) {
        self.modifiedMilliseconds = modifiedMilliseconds
        self.fileSize = fileSize
    }
}

public struct DiscoveredImage: Identifiable, Hashable, Sendable {
    public let id: String
    public let url: URL
    public let fileName: String
    public let modifiedAt: Date
    public let fingerprint: FileFingerprint

    public init(
        id: String,
        url: URL,
        fileName: String,
        modifiedAt: Date,
        fingerprint: FileFingerprint
    ) {
        self.id = id
        self.url = url
        self.fileName = fileName
        self.modifiedAt = modifiedAt
        self.fingerprint = fingerprint
    }
}

public struct ClassificationResult: Codable, Equatable, Sendable {
    public var category: AlbumCategory
    public var confidence: Double
    public var reason: String
    public var ocrText: String

    public init(category: AlbumCategory, confidence: Double, reason: String, ocrText: String) {
        self.category = category
        self.confidence = confidence
        self.reason = reason
        self.ocrText = ocrText
    }
}

/// Cached analysis for one exact file fingerprint. Caches contain OCR text and
/// metadata only; originals are never stored here.
public struct CachedAnalysis: Codable, Equatable, Sendable {
    public var fingerprint: FileFingerprint
    public var pixelWidth: Int
    public var pixelHeight: Int
    public var category: AlbumCategory
    public var confidence: Double
    public var reason: String
    public var ocrText: String
    public var analyzedAt: Date
    /// Bumped whenever classification thresholds or signals change, so an app
    /// update re-checks old indexes instead of trusting an obsolete category.
    public var engineVersion: Int

    public init(
        fingerprint: FileFingerprint,
        pixelWidth: Int,
        pixelHeight: Int,
        category: AlbumCategory,
        confidence: Double,
        reason: String,
        ocrText: String,
        analyzedAt: Date = Date(),
        engineVersion: Int = ScreenshotClassifier.currentVersion
    ) {
        self.fingerprint = fingerprint
        self.pixelWidth = pixelWidth
        self.pixelHeight = pixelHeight
        self.category = category
        self.confidence = confidence
        self.reason = reason
        self.ocrText = ocrText
        self.analyzedAt = analyzedAt
        self.engineVersion = engineVersion
    }

    enum CodingKeys: String, CodingKey {
        case fingerprint
        case pixelWidth
        case pixelHeight
        case category
        case confidence
        case reason
        case ocrText
        case analyzedAt
        case engineVersion
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        fingerprint = try container.decode(FileFingerprint.self, forKey: .fingerprint)
        pixelWidth = try container.decode(Int.self, forKey: .pixelWidth)
        pixelHeight = try container.decode(Int.self, forKey: .pixelHeight)
        category = try container.decode(AlbumCategory.self, forKey: .category)
        confidence = try container.decode(Double.self, forKey: .confidence)
        reason = try container.decode(String.self, forKey: .reason)
        ocrText = try container.decode(String.self, forKey: .ocrText)
        analyzedAt = try container.decodeIfPresent(Date.self, forKey: .analyzedAt) ?? Date()
        engineVersion = try container.decodeIfPresent(Int.self, forKey: .engineVersion) ?? 0
    }
}

/// Lightweight extraction of the classifier's image signals.
public struct VisualSignals: Equatable, Sendable {
    public var colorfulness: Double
    public var brightness: Double

    public init(colorfulness: Double, brightness: Double) {
        self.colorfulness = colorfulness
        self.brightness = brightness
    }
}
