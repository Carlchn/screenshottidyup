import Foundation

public enum ImageDiscovery {
    public static let supportedExtensions: Set<String> = [
        "png", "jpg", "jpeg", "heic", "heif", "tif", "tiff", "webp", "bmp", "gif"
    ]

    private static let screenshotMarkers: [String] = [
        "截屏", "截图", "截圖", "屏幕快照", "屏幕截图",
        "screenshot", "screen shot", "screen_shot", "screencapture", "screen capture",
        "cleanshot", "snipaste", "qq截图", "微信截图", "wechat image", "wechatimg",
        "snagit", "flameshot", "wx_camera"
    ]

    public static func isSupportedImage(fileName: String) -> Bool {
        supportedExtensions.contains((fileName as NSString).pathExtension.lowercased())
    }

    /// The name-based test is deliberately conservative. Renamed screenshots can
    /// still be included by enabling "扫描所有图片" in Settings.
    public static func looksLikeScreenshot(fileName: String) -> Bool {
        let normalized = fileName.precomposedStringWithCompatibilityMapping.lowercased()
        return screenshotMarkers.contains { normalized.contains($0) }
    }

    public static func isCandidate(fileName: String, includeAllImages: Bool) -> Bool {
        guard isSupportedImage(fileName: fileName) else { return false }
        return includeAllImages || looksLikeScreenshot(fileName: fileName)
    }
}

public enum DesktopScanner {
    /// Lists candidate images without changing anything on disk. Files that
    /// disappear or become unreadable mid-scan are skipped rather than failing
    /// the whole scan. Folder-level errors (permission, missing folder) propagate.
    public static func scan(
        folderURL: URL,
        includeAllImages: Bool,
        fileManager: FileManager = .default
    ) throws -> [DiscoveredImage] {
        let keys: [URLResourceKey] = [.isRegularFileKey, .contentModificationDateKey, .fileSizeKey]
        let urls = try fileManager.contentsOfDirectory(
            at: folderURL,
            includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles]
        )

        var results: [DiscoveredImage] = []
        results.reserveCapacity(urls.count / 2)

        for url in urls {
            let fileName = url.lastPathComponent
            guard ImageDiscovery.isCandidate(fileName: fileName, includeAllImages: includeAllImages) else { continue }
            do {
                let values = try url.resourceValues(forKeys: Set(keys))
                guard values.isRegularFile == true else { continue }
                let size = Int64(values.fileSize ?? 0)
                let modifiedAt = values.contentModificationDate ?? .distantPast
                let modifiedMilliseconds = Int64((modifiedAt.timeIntervalSince1970 * 1000).rounded())
                let fingerprint = FileFingerprint(
                    modifiedMilliseconds: modifiedMilliseconds,
                    fileSize: size
                )
                let id = url.standardizedFileURL.path
                results.append(
                    DiscoveredImage(
                        id: id,
                        url: url.standardizedFileURL,
                        fileName: fileName,
                        modifiedAt: modifiedAt,
                        fingerprint: fingerprint
                    )
                )
            } catch {
                // The file was removed or changed between listing and inspection.
                continue
            }
        }
        return results
    }
}
