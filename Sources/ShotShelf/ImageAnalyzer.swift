import CoreGraphics
import Foundation
import ImageIO
import ShotShelfCore
import Vision

/// Limits concurrent Vision requests so a full Desktop never monopolises the machine.
actor ImageAnalyzer {
    private let limit: Int
    private var active = 0
    private var waiters: [CheckedContinuation<Void, Never>] = []

    init(limit: Int = 3) {
        self.limit = max(1, limit)
    }

    func analyze(url: URL, fingerprint: FileFingerprint) async -> CachedAnalysis? {
        await acquire()
        defer { release() }
        guard !Task.isCancelled else { return nil }
        return await Task.detached(priority: .utility) {
            ImageAnalyzer.analyzeNow(url: url, fingerprint: fingerprint)
        }.value
    }

    private func acquire() async {
        if active < limit {
            active += 1
            return
        }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            waiters.append(continuation)
        }
    }

    private func release() {
        if waiters.isEmpty {
            active -= 1
        } else {
            let next = waiters.removeFirst()
            next.resume()
        }
    }

    private nonisolated static func analyzeNow(
        url: URL,
        fingerprint: FileFingerprint
    ) -> CachedAnalysis? {
        if Task.isCancelled { return nil }
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        guard CGImageSourceGetCount(source) > 0 else { return nil }

        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as NSDictionary?
        let pixelWidth = (properties?[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue ?? 0
        let pixelHeight = (properties?[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue ?? 0
        guard pixelWidth > 0, pixelHeight > 0 else { return nil }

        let ocrImage = thumbnail(from: source, maxPixel: 2_200)
        let statsImage = thumbnail(from: source, maxPixel: 72)
        guard let ocrImage else { return nil }
        if Task.isCancelled { return nil }

        let ocrText = recognizeText(in: ocrImage)
        if Task.isCancelled { return nil }
        let signals = visualSignals(from: statsImage ?? ocrImage)
        let result = ScreenshotClassifier.classify(
            ocrText: ocrText,
            width: pixelWidth,
            height: pixelHeight,
            signals: signals
        )
        return CachedAnalysis(
            fingerprint: fingerprint,
            pixelWidth: pixelWidth,
            pixelHeight: pixelHeight,
            category: result.category,
            confidence: result.confidence,
            reason: result.reason,
            ocrText: result.ocrText
        )
    }

    private nonisolated static func thumbnail(from source: CGImageSource, maxPixel: Int) -> CGImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    private nonisolated static func recognizeText(in image: CGImage) -> String {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["zh-Hans", "en-US"]
        request.usesLanguageCorrection = false
        request.minimumTextHeight = 0.006

        let handler = VNImageRequestHandler(cgImage: image, orientation: .up, options: [:])
        do {
            try handler.perform([request])
        } catch {
            return ""
        }

        let observations = (request.results ?? []).sorted { lhs, rhs in
            let yDifference = lhs.boundingBox.midY - rhs.boundingBox.midY
            if abs(yDifference) > 0.012 {
                return yDifference > 0
            }
            return lhs.boundingBox.minX < rhs.boundingBox.minX
        }
        let lines = observations.compactMap { $0.topCandidates(1).first?.string }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        return String(lines.joined(separator: "\n").prefix(12_000))
    }

    /// A tiny sRGB pass gives mean saturation and luma for low-text diagnostics.
    private nonisolated static func visualSignals(from image: CGImage) -> VisualSignals {
        let dimension = 64
        let bytesPerRow = dimension * 4
        var pixels = [UInt8](repeating: 0, count: bytesPerRow * dimension)
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: &pixels,
            width: dimension,
            height: dimension,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return VisualSignals(colorfulness: 0, brightness: 0.5)
        }
        context.interpolationQuality = .medium
        context.draw(image, in: CGRect(x: 0, y: 0, width: dimension, height: dimension))

        var saturationTotal = 0.0
        var lumaTotal = 0.0
        var count = 0.0
        for index in stride(from: 0, to: pixels.count, by: 4) {
            let alpha = Double(pixels[index + 3]) / 255
            guard alpha > 0.05 else { continue }
            let r = Double(pixels[index]) / 255
            let g = Double(pixels[index + 1]) / 255
            let b = Double(pixels[index + 2]) / 255
            let maximum = max(r, g, b)
            let minimum = min(r, g, b)
            let saturation = maximum > 0.001 ? (maximum - minimum) / maximum : 0
            saturationTotal += saturation
            lumaTotal += 0.2126 * r + 0.7152 * g + 0.0722 * b
            count += 1
        }
        guard count > 0 else { return VisualSignals(colorfulness: 0, brightness: 0.5) }
        return VisualSignals(
            colorfulness: saturationTotal / count,
            brightness: lumaTotal / count
        )
    }
}
