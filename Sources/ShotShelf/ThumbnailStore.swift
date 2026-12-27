import AppKit
import Foundation
import ImageIO

/// In-memory only. Source screenshots are never copied into a cache folder.
final class ThumbnailStore: @unchecked Sendable {
    static let shared = ThumbnailStore()

    private let cache = NSCache<NSString, NSImage>()
    private let lock = NSLock()
    private var inFlight: [NSString: Task<NSImage?, Never>] = [:]

    private init() {
        cache.countLimit = 320
        cache.totalCostLimit = 180 * 1024 * 1024
    }

    func cached(for shot: Shot, maxPixel: CGFloat = 512) -> NSImage? {
        cache.object(forKey: cacheKey(for: shot, maxPixel: maxPixel))
    }

    func thumbnail(for shot: Shot, maxPixel: CGFloat = 512) async -> NSImage? {
        let key = cacheKey(for: shot, maxPixel: maxPixel)
        if let existing = cache.object(forKey: key) {
            return existing
        }
        return await loadTask(for: key, url: shot.url, maxPixel: Int(maxPixel)).value
    }

    /// Coalesces repeated requests for the same thumbnail. A re-rendered grid,
    /// the inspector and a quick scroll can all ask for the same image; only
    /// one ImageIO decode is performed and every caller awaits its result.
    private func loadTask(
        for key: NSString,
        url: URL,
        maxPixel: Int
    ) -> Task<NSImage?, Never> {
        lock.lock()
        if let existing = inFlight[key] {
            lock.unlock()
            return existing
        }
        let task = Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return nil as NSImage? }
            let image = ThumbnailStore.downsample(url: url, maxPixel: maxPixel)
            return self.finishLoad(key: key, image: image)
        }
        inFlight[key] = task
        lock.unlock()
        return task
    }

    /// Synchronous so the lock is never held across an await.
    private func finishLoad(key: NSString, image: NSImage?) -> NSImage? {
        if let image {
            let cost = Int(max(image.size.width, 1) * max(image.size.height, 1) * 4)
            cache.setObject(image, forKey: key, cost: cost)
        }
        lock.lock()
        inFlight.removeValue(forKey: key)
        lock.unlock()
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
