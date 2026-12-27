import XCTest
import ShotShelfCore

final class ClassifierTests: XCTestCase {
    private let neutral = VisualSignals(colorfulness: 0.12, brightness: 0.86)

    private func classify(
        _ text: String,
        signals: VisualSignals? = nil
    ) -> ClassificationResult {
        ScreenshotClassifier.classify(
            ocrText: text,
            width: 2560,
            height: 1600,
            signals: signals ?? neutral
        )
    }

    func testChatScreenshot() {
        let result = classify("微信\n产品讨论群 (8)\n昨天 下午 3:20\n语音通话\n发送")
        XCTAssertEqual(result.category, .chat)
        XCTAssertTrue(result.reason.contains("微信"))
        XCTAssertGreaterThan(result.confidence, 0.6)
    }

    func testBrowserScreenshot() {
        let result = classify("新建标签页\n搜索或输入网址\nhttps://example.com/docs\n历史记录\n收藏夹")
        XCTAssertEqual(result.category, .web)
        XCTAssertTrue(result.reason.contains("网址") || result.reason.contains("新建标签页"))
    }

    func testCodeScreenshot() {
        let result = classify(
            "import Foundation\nfunc greet(name: String) -> String {\n    const value = name.lowercased();\n    return value\n}",
            signals: VisualSignals(colorfulness: 0.08, brightness: 0.18)
        )
        XCTAssertEqual(result.category, .code)
        XCTAssertGreaterThan(result.confidence, 0.6)
    }

    func testCodeWithoutAppChrome() {
        let result = classify("const total = items.map((item) => item.price).reduce((a, b) => a + b, 0);\nconsole.log(total);")
        XCTAssertEqual(result.category, .code)
    }

    func testDesignReference() {
        let result = classify(
            "Figma\nUntitled\nLayers",
            signals: VisualSignals(colorfulness: 0.55, brightness: 0.64)
        )
        XCTAssertEqual(result.category, .design)
        XCTAssertTrue(result.reason.contains("色彩") || result.reason.contains("Figma"))
    }

    func testImageHeavyPoster() {
        let result = classify(
            "",
            signals: VisualSignals(colorfulness: 0.5, brightness: 0.55)
        )
        XCTAssertEqual(result.category, .design)
    }

    func testColourfulImageWithNeutralMarginIsDesign() {
        let result = classify(
            "",
            signals: VisualSignals(colorfulness: 0.32, brightness: 0.75)
        )
        XCTAssertEqual(result.category, .design)
        XCTAssertTrue(result.reason.contains("色彩"))
    }

    func testWorkDocument() {
        let body = String(
            repeating: "会议纪要：项目进度与需求评审。客户确认了本季度交付清单，下一步需要完成预算表、合同和审批流程。\n",
            count: 8
        )
        let result = classify(body)
        XCTAssertEqual(result.category, .work)
    }

    func testDensePlainTextReadsAsDocument() {
        let body = (0..<18)
            .map { "第\($0 + 1)条 记录了一项需要跟进的事项，并在本周内完成了相应说明和后续安排。" }
            .joined(separator: "\n")
        let result = classify(body)
        XCTAssertEqual(result.category, .work)
        XCTAssertTrue(result.reason.contains("正文"))
    }

    func testLifeScreenshot() {
        let result = classify("高德地图\n路线\n打车\n导航\n预计 18 分钟到达")
        XCTAssertEqual(result.category, .life)
    }

    func testUnknownTextDoesNotForceACategory() {
        let result = classify("qwerty\nzzzzz", signals: VisualSignals(colorfulness: 0.06, brightness: 0.72))
        XCTAssertEqual(result.category, .other)
        XCTAssertTrue(result.reason.contains("没有发现"))
        XCTAssertLessThan(result.confidence, 0.5)
    }

    func testEmptyOCRIsOther() {
        let result = classify("", signals: VisualSignals(colorfulness: 0.08, brightness: 0.9))
        XCTAssertEqual(result.category, .other)
    }

    func testConfidenceIsAlwaysAValidProbability() {
        let samples = [
            "微信 发送 聊天记录",
            "https://www.example.com",
            "Some random text",
            ""
        ]
        for sample in samples {
            for saturation in [0.0, 0.25, 0.5, 0.75] {
                let result = classify(sample, signals: VisualSignals(colorfulness: saturation, brightness: 0.5))
                XCTAssertGreaterThanOrEqual(result.confidence, 0)
                XCTAssertLessThanOrEqual(result.confidence, 1)
                XCTAssertFalse(result.reason.isEmpty)
                XCTAssertLessThanOrEqual(result.ocrText.count, 12_000)
            }
        }
    }

    func testOCRLengthIsCapped() {
        let result = classify(String(repeating: "文字", count: 10_000))
        XCTAssertLessThanOrEqual(result.ocrText.count, 12_000)
    }
}
