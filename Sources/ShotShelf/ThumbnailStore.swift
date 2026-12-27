import AppKit
import Foundation
import ImageIO

/// In-memory only. Source screenshots are never copied into a cache folder.
final class ThumbnailStore: @unchecked Sendable {
    static let shared = ThumbnailStore()

    private let cache = NSCache<NSString, NSImage>()
    private let lock = NSLock()

    private init() {
        cache.countLimit = 320
        cache.totalCostLimit = 180 * 1024 * 1024
    }

    func cached(for shot: Shot, maxPixel: CGFloat = 720) -> NSImage? {
        cache.object(forKey: cacheKey(for: shot, maxPixel: maxPixel))
    }

    func thumbnail(for shot: Shot, maxPixel: CGFloat = 720) async -> NSImage? {
        let key = cacheKey(for: shot, maxPixel: maxPixel)
        if let existing = cache.object(forKey: key) {
            return existing
        }
        let url = shot.url
        let pixelSize = Int(maxPixel)
        let image = await Task.detached(priority: .userInitiated) {
            ThumbnailStore.downsample(url: url, maxPixel: pixelSize)
        }.value
        guard let image, !Task.isCancelled else { return nil }
        let cost = Int(max(image.size.width, 1) * max(image.size.height, 1) * 4)
        cache.setObject(image, forKey: key, cost: cost)
        return image
    }

    private func cacheKey(for shot: Shot, maxPixel: CGFloat) -> NSString {
        "\(shot.thumbnailCacheKey)|\(Int(maxPixel))" as NSString
    }

    private static func downsample(url: URL, maxPixel: Int) -> NSImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return NSImage(
            cgImage: cgImage,
            size: NSSize(width: cgImage.width, height: cgImage.height)
        )
    }
}
