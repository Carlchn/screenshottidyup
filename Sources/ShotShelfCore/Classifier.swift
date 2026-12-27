import Foundation

public enum ScreenshotClassifier {
    /// 2: lowered the visual-only threshold so image-heavy references with a
    /// generous amount of neutral margin still read as design inspiration.
    public static let currentVersion = 2

    private struct Keyword {
        let phrase: String
        let weight: Double
    }

    private static let rules: [AlbumCategory: [Keyword]] = [
        .work: [
            Keyword(phrase: "会议纪要", weight: 3.0),
            Keyword(phrase: "会议记录", weight: 2.8),
            Keyword(phrase: "项目进度", weight: 2.6),
            Keyword(phrase: "需求文档", weight: 2.8),
            Keyword(phrase: "产品方案", weight: 2.4),
            Keyword(phrase: "项目计划", weight: 2.4),
            Keyword(phrase: "工作汇报", weight: 2.8),
            Keyword(phrase: "周报", weight: 2.2),
            Keyword(phrase: "月报", weight: 2.2),
            Keyword(phrase: "年度总结", weight: 2.6),
            Keyword(phrase: "合同", weight: 2.4),
            Keyword(phrase: "发票", weight: 2.2),
            Keyword(phrase: "报价单", weight: 2.5),
            Keyword(phrase: "简历", weight: 2.4),
            Keyword(phrase: "论文", weight: 2.2),
            Keyword(phrase: "参考文献", weight: 2.0),
            Keyword(phrase: "课程表", weight: 2.2),
            Keyword(phrase: "成绩单", weight: 2.2),
            Keyword(phrase: "预算表", weight: 2.4),
            Keyword(phrase: "审批", weight: 1.8),
            Keyword(phrase: "请假申请", weight: 2.4),
            Keyword(phrase: "报销", weight: 2.0),
            Keyword(phrase: "绩效考核", weight: 2.4),
            Keyword(phrase: "需求评审", weight: 2.4),
            Keyword(phrase: "交付清单", weight: 2.2),
            Keyword(phrase: "会议", weight: 1.3),
            Keyword(phrase: "项目", weight: 0.9),
            Keyword(phrase: "客户", weight: 1.0),
            Keyword(phrase: "方案", weight: 0.9),
            Keyword(phrase: "报告", weight: 1.2),
            Keyword(phrase: "文档", weight: 1.3),
            Keyword(phrase: "通知", weight: 0.9),
            Keyword(phrase: "表格", weight: 1.2),
            Keyword(phrase: "幻灯片", weight: 1.5),
            Keyword(phrase: "演示文稿", weight: 1.8),
            Keyword(phrase: "excel", weight: 1.8),
            Keyword(phrase: "powerpoint", weight: 1.8),
            Keyword(phrase: "word", weight: 1.4),
            Keyword(phrase: "ppt", weight: 1.6),
            Keyword(phrase: "meeting", weight: 1.6),
            Keyword(phrase: "invoice", weight: 2.2),
            Keyword(phrase: "proposal", weight: 1.8),
            Keyword(phrase: "resume", weight: 2.0),
            Keyword(phrase: "agenda", weight: 1.6),
            Keyword(phrase: "document", weight: 1.4)
        ],
        .chat: [
            Keyword(phrase: "企业微信", weight: 3.4),
            Keyword(phrase: "微信", weight: 3.0),
            Keyword(phrase: "wechat", weight: 3.0),
            Keyword(phrase: "钉钉", weight: 3.0),
            Keyword(phrase: "飞书", weight: 2.8),
            Keyword(phrase: "feishu", weight: 2.8),
            Keyword(phrase: "slack", weight: 2.8),
            Keyword(phrase: "discord", weight: 2.8),
            Keyword(phrase: "telegram", weight: 2.8),
            Keyword(phrase: "whatsapp", weight: 2.8),
            Keyword(phrase: "imessage", weight: 2.8),
            Keyword(phrase: "messenger", weight: 2.6),
            Keyword(phrase: "群聊", weight: 2.8),
            Keyword(phrase: "聊天记录", weight: 2.8),
            Keyword(phrase: "聊天", weight: 2.4),
            Keyword(phrase: "通讯录", weight: 2.0),
            Keyword(phrase: "语音消息", weight: 2.8),
            Keyword(phrase: "按住 说话", weight: 2.8),
            Keyword(phrase: "撤回了一条消息", weight: 2.8),
            Keyword(phrase: "拍了拍", weight: 2.6),
            Keyword(phrase: "对方正在输入", weight: 2.8),
            Keyword(phrase: "未读消息", weight: 2.6),
            Keyword(phrase: "消息记录", weight: 2.4),
            Keyword(phrase: "发送消息", weight: 2.4),
            Keyword(phrase: "发送", weight: 1.5),
            Keyword(phrase: "语音通话", weight: 2.2),
            Keyword(phrase: "视频通话", weight: 2.2),
            Keyword(phrase: "朋友圈", weight: 1.8),
            Keyword(phrase: "消息", weight: 1.0),
            Keyword(phrase: "qq", weight: 1.2),
            Keyword(phrase: "表情", weight: 0.8)
        ],
        .web: [
            Keyword(phrase: "搜索或输入网址", weight: 3.2),
            Keyword(phrase: "搜索或输入", weight: 2.6),
            Keyword(phrase: "新建标签页", weight: 2.8),
            Keyword(phrase: "无痕模式", weight: 2.8),
            Keyword(phrase: "无痕窗口", weight: 2.8),
            Keyword(phrase: "历史记录", weight: 2.0),
            Keyword(phrase: "扩展程序", weight: 2.2),
            Keyword(phrase: "收藏夹", weight: 2.2),
            Keyword(phrase: "书签栏", weight: 2.4),
            Keyword(phrase: "地址栏", weight: 2.4),
            Keyword(phrase: "浏览记录", weight: 2.4),
            Keyword(phrase: "http://", weight: 2.8),
            Keyword(phrase: "https://", weight: 2.8),
            Keyword(phrase: "www.", weight: 2.2),
            Keyword(phrase: "google", weight: 1.6),
            Keyword(phrase: "百度一下", weight: 2.4),
            Keyword(phrase: "百度搜索", weight: 2.4),
            Keyword(phrase: "必应", weight: 1.6),
            Keyword(phrase: "github", weight: 1.4),
            Keyword(phrase: "知乎", weight: 1.8),
            Keyword(phrase: "微博", weight: 1.8),
            Keyword(phrase: "哔哩哔哩", weight: 2.0),
            Keyword(phrase: "bilibili", weight: 2.0),
            Keyword(phrase: "youtube", weight: 2.0),
            Keyword(phrase: "小红书", weight: 1.6),
            Keyword(phrase: "淘宝", weight: 1.4),
            Keyword(phrase: "京东", weight: 1.4),
            Keyword(phrase: "维基百科", weight: 2.4),
            Keyword(phrase: "wikipedia", weight: 2.2),
            Keyword(phrase: "登录", weight: 0.8),
            Keyword(phrase: "注册", weight: 0.7),
            Keyword(phrase: "网页", weight: 1.1),
            Keyword(phrase: "浏览器", weight: 2.0),
            Keyword(phrase: "搜索", weight: 0.8)
        ],
        .design: [
            Keyword(phrase: "figma", weight: 3.0),
            Keyword(phrase: "sketch", weight: 2.0),
            Keyword(phrase: "photoshop", weight: 3.0),
            Keyword(phrase: "illustrator", weight: 3.0),
            Keyword(phrase: "canva", weight: 2.6),
            Keyword(phrase: "pixso", weight: 2.8),
            Keyword(phrase: "mastergo", weight: 2.8),
            Keyword(phrase: "即时设计", weight: 2.8),
            Keyword(phrase: "midjourney", weight: 2.6),
            Keyword(phrase: "comfyui", weight: 2.6),
            Keyword(phrase: "stable diffusion", weight: 2.6),
            Keyword(phrase: "画布", weight: 1.8),
            Keyword(phrase: "图层", weight: 2.2),
            Keyword(phrase: "蒙版", weight: 2.2),
            Keyword(phrase: "色板", weight: 2.4),
            Keyword(phrase: "设计稿", weight: 2.6),
            Keyword(phrase: "设计系统", weight: 2.4),
            Keyword(phrase: "海报", weight: 2.0),
            Keyword(phrase: "排版", weight: 1.8),
            Keyword(phrase: "灵感", weight: 1.8),
            Keyword(phrase: "素材库", weight: 2.0),
            Keyword(phrase: "参考图", weight: 2.2),
            Keyword(phrase: "渐变", weight: 1.6),
            Keyword(phrase: "圆角", weight: 1.2),
            Keyword(phrase: "填充", weight: 0.9),
            Keyword(phrase: "描边", weight: 1.4),
            Keyword(phrase: "钢笔工具", weight: 2.2),
            Keyword(phrase: "图层样式", weight: 2.4),
            Keyword(phrase: "unsplash", weight: 2.2),
            Keyword(phrase: "dribbble", weight: 2.4),
            Keyword(phrase: "pinterest", weight: 2.2),
            Keyword(phrase: "behance", weight: 2.4),
            Keyword(phrase: "站酷", weight: 2.2),
            Keyword(phrase: "花瓣网", weight: 2.2),
            Keyword(phrase: "pantone", weight: 2.2),
            Keyword(phrase: "配色", weight: 1.6),
            Keyword(phrase: "插画", weight: 1.8),
            Keyword(phrase: "图标", weight: 1.1),
            Keyword(phrase: "字体", weight: 0.8),
            Keyword(phrase: "字号", weight: 0.8)
        ],
        .code: [
            Keyword(phrase: "import ", weight: 2.2),
            Keyword(phrase: "func ", weight: 2.2),
            Keyword(phrase: "const ", weight: 2.0),
            Keyword(phrase: "let ", weight: 1.4),
            Keyword(phrase: "var ", weight: 1.4),
            Keyword(phrase: "class ", weight: 1.8),
            Keyword(phrase: "struct ", weight: 1.8),
            Keyword(phrase: "enum ", weight: 1.6),
            Keyword(phrase: "def ", weight: 2.0),
            Keyword(phrase: "return ", weight: 1.8),
            Keyword(phrase: "function ", weight: 1.8),
            Keyword(phrase: "public ", weight: 1.2),
            Keyword(phrase: "private ", weight: 1.2),
            Keyword(phrase: "static ", weight: 1.4),
            Keyword(phrase: "async ", weight: 1.6),
            Keyword(phrase: "await ", weight: 1.6),
            Keyword(phrase: "console.log", weight: 2.6),
            Keyword(phrase: "println", weight: 2.4),
            Keyword(phrase: "error:", weight: 2.2),
            Keyword(phrase: "warning:", weight: 2.0),
            Keyword(phrase: "exception", weight: 2.2),
            Keyword(phrase: "traceback", weight: 2.8),
            Keyword(phrase: "stack trace", weight: 2.8),
            Keyword(phrase: "nullpointer", weight: 2.4),
            Keyword(phrase: "segmentation fault", weight: 2.8),
            Keyword(phrase: "npm ", weight: 2.2),
            Keyword(phrase: "pnpm ", weight: 2.2),
            Keyword(phrase: "yarn ", weight: 2.0),
            Keyword(phrase: "pip install", weight: 2.4),
            Keyword(phrase: "git ", weight: 1.8),
            Keyword(phrase: "commit", weight: 1.8),
            Keyword(phrase: "merge", weight: 1.4),
            Keyword(phrase: "localhost", weight: 2.2),
            Keyword(phrase: "127.0.0.1", weight: 2.2),
            Keyword(phrase: ":3000", weight: 2.2),
            Keyword(phrase: "xcode", weight: 2.4),
            Keyword(phrase: "android studio", weight: 2.6),
            Keyword(phrase: "visual studio", weight: 2.6),
            Keyword(phrase: "intellij", weight: 2.6),
            Keyword(phrase: "pycharm", weight: 2.6),
            Keyword(phrase: "webstorm", weight: 2.6),
            Keyword(phrase: "vscode", weight: 2.6),
            Keyword(phrase: "vs code", weight: 2.6),
            Keyword(phrase: "pull request", weight: 2.2),
            Keyword(phrase: "repository", weight: 1.8),
            Keyword(phrase: "package.json", weight: 2.6),
            Keyword(phrase: "node_modules", weight: 2.6),
            Keyword(phrase: "docker", weight: 2.0),
            Keyword(phrase: "kubernetes", weight: 2.2),
            Keyword(phrase: "terminal", weight: 2.0),
            Keyword(phrase: "bash", weight: 1.8),
            Keyword(phrase: "zsh", weight: 1.8),
            Keyword(phrase: "select ", weight: 1.6),
            Keyword(phrase: "where ", weight: 1.0),
            Keyword(phrase: "json", weight: 1.0),
            Keyword(phrase: "sdk", weight: 1.0),
            Keyword(phrase: "api", weight: 0.8)
        ],
        .life: [
            Keyword(phrase: "天气", weight: 2.4),
            Keyword(phrase: "气温", weight: 2.2),
            Keyword(phrase: "地图", weight: 2.0),
            Keyword(phrase: "导航", weight: 1.8),
            Keyword(phrase: "打车", weight: 2.4),
            Keyword(phrase: "滴滴", weight: 2.4),
            Keyword(phrase: "高德地图", weight: 2.6),
            Keyword(phrase: "百度地图", weight: 2.6),
            Keyword(phrase: "公交", weight: 1.4),
            Keyword(phrase: "地铁", weight: 1.4),
            Keyword(phrase: "机票", weight: 2.2),
            Keyword(phrase: "火车票", weight: 2.2),
            Keyword(phrase: "酒店", weight: 1.8),
            Keyword(phrase: "餐厅", weight: 1.6),
            Keyword(phrase: "外卖", weight: 2.2),
            Keyword(phrase: "美团", weight: 2.4),
            Keyword(phrase: "饿了么", weight: 2.4),
            Keyword(phrase: "付款", weight: 1.8),
            Keyword(phrase: "支付成功", weight: 2.4),
            Keyword(phrase: "支付", weight: 1.2),
            Keyword(phrase: "余额", weight: 2.0),
            Keyword(phrase: "购物车", weight: 2.0),
            Keyword(phrase: "收货地址", weight: 2.4),
            Keyword(phrase: "订单详情", weight: 2.4),
            Keyword(phrase: "订单", weight: 1.1),
            Keyword(phrase: "快递", weight: 2.2),
            Keyword(phrase: "物流", weight: 1.8),
            Keyword(phrase: "日历", weight: 1.8),
            Keyword(phrase: "提醒事项", weight: 2.2),
            Keyword(phrase: "闹钟", weight: 2.0),
            Keyword(phrase: "步数", weight: 2.2),
            Keyword(phrase: "心率", weight: 2.2),
            Keyword(phrase: "睡眠", weight: 1.8),
            Keyword(phrase: "歌单", weight: 1.8),
            Keyword(phrase: "播放", weight: 1.2),
            Keyword(phrase: "电影", weight: 1.4),
            Keyword(phrase: "游戏", weight: 1.2),
            Keyword(phrase: "行程", weight: 1.8),
            Keyword(phrase: "旅行", weight: 1.8),
            Keyword(phrase: "景点", weight: 1.8),
            Keyword(phrase: "门票", weight: 1.8),
            Keyword(phrase: "医院", weight: 1.4),
            Keyword(phrase: "挂号", weight: 2.0),
            Keyword(phrase: "缴费", weight: 1.8),
            Keyword(phrase: "医保", weight: 2.0),
            Keyword(phrase: "公积金", weight: 2.0),
            Keyword(phrase: "信用卡", weight: 1.8),
            Keyword(phrase: "还款", weight: 2.0),
            Keyword(phrase: "转账", weight: 2.0),
            Keyword(phrase: "红包", weight: 1.8)
        ]
    ]

    /// Classifies one screenshot from OCR text and two cheap visual signals.
    public static func classify(
        ocrText: String,
        width: Int,
        height: Int,
        signals: VisualSignals
    ) -> ClassificationResult {
        let cleaned = ocrText.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = cleaned.precomposedStringWithCompatibilityMapping.lowercased()
        let compactLength = normalized.unicodeScalars.filter { !CharacterSet.whitespacesAndNewlines.contains($0) }.count
        let lineCount = cleaned.split(whereSeparator: \.isNewline).count

        var scores: [AlbumCategory: Double] = [:]
        var matched: [AlbumCategory: [Keyword]] = [:]

        for (category, keywords) in rules {
            var categoryScore = 0.0
            var matches: [Keyword] = []
            for keyword in keywords where normalized.contains(keyword.phrase) {
                categoryScore += keyword.weight
                matches.append(keyword)
            }
            // Many weak cues should not overwhelm one unmistakable cue.
            categoryScore = min(categoryScore, 4.3)
            scores[category] = categoryScore
            matched[category] = matches.sorted { $0.weight > $1.weight }
        }

        var notes: [AlbumCategory: [String]] = [:]
        var visualDesignSignal = false

        // Code-like punctuation is a strong signal independent of vocabulary.
        let syntaxCharacters = Set("{}[]();=<>")
        let syntaxCount = normalized.unicodeScalars.reduce(into: 0) { partial, scalar in
            if syntaxCharacters.contains(Character(scalar)) { partial += 1 }
        }
        let strongSyntax = ["=>", "</", "/>", "//", "/*", "*/", "!=", "==", "&&", "||", "->", "::", "++", "--"]
        let strongSyntaxCount = strongSyntax.reduce(0) { $0 + occurrences(of: $1, in: normalized) }
        if compactLength > 32 {
            let bonus = min(2.8, Double(syntaxCount) * 0.22 + Double(strongSyntaxCount) * 0.35)
            if bonus >= 0.6 {
                scores[.code, default: 0] += bonus
                notes[.code, default: []].append("画面里有较多代码符号")
            }
        }

        // URLs and search/browser syntax belong to the web even with little text.
        let urlCount = occurrences(of: "http://", in: normalized)
            + occurrences(of: "https://", in: normalized)
            + occurrences(of: "www.", in: normalized)
        if urlCount > 0 {
            scores[.web, default: 0] += min(1.6, Double(urlCount) * 0.8)
            notes[.web, default: []].append("出现了网址")
        }

        // Dense, lightly formatted text reads as a document.
        if compactLength > 260 && lineCount > 6 && syntaxCount < 10 {
            scores[.work, default: 0] += 1.4
            notes[.work, default: []].append("识别到较长的正文")
        }
        if compactLength > 600 && syntaxCount < 18 {
            scores[.work, default: 0] += 0.6
        }

        // Image-heavy, colourful shots with little text are usually visual references.
        if compactLength < 45 {
            if signals.colorfulness > 0.42 {
                scores[.design, default: 0] += 2.7
                visualDesignSignal = true
            } else if signals.colorfulness > 0.30 {
                scores[.design, default: 0] += 2.2
                visualDesignSignal = true
            } else if signals.colorfulness > 0.22 {
                scores[.design, default: 0] += 1.4
            }
        } else if compactLength < 120 && signals.colorfulness > 0.36 {
            scores[.design, default: 0] += 0.8
        }

        // A conversation with timestamps is more likely a chat even when app names are cut off.
        if !(matched[.chat] ?? []).isEmpty {
            let timeMarkers = ["上午", "下午", "昨天", "星期", "刚刚", "在线"]
            if timeMarkers.contains(where: { normalized.contains($0) }) {
                scores[.chat, default: 0] += 0.6
            }
        }

        let ranked = scores
            .filter { $0.value > 0 && $0.key != .other }
            .sorted { lhs, rhs in
                if lhs.value == rhs.value {
                    return tieBreakIndex(lhs.key) < tieBreakIndex(rhs.key)
                }
                return lhs.value > rhs.value
            }

        guard let best = ranked.first, best.value >= 2.0 else {
            let reason = "没有发现足够明确的分类线索，等待你整理"
            return ClassificationResult(category: .other, confidence: 0.34, reason: reason, ocrText: String(cleaned.prefix(12_000)))
        }

        let secondScore = ranked.dropFirst().first?.value ?? 0
        let margin = max(0, best.value - secondScore)
        let confidence = min(0.97, 0.46 + min(best.value, 4.0) * 0.085 + min(margin, 3.0) * 0.055)

        let keywordHits = (matched[best.key] ?? []).prefix(2).map { "「\($0.phrase)」" }.joined(separator: "、")
        var reasonParts: [String] = []
        if !keywordHits.isEmpty {
            reasonParts.append("命中\(keywordHits)")
        }
        if let extra = notes[best.key]?.first, !extra.isEmpty {
            reasonParts.append(extra)
        }
        if best.key == .design, visualDesignSignal {
            reasonParts.append("画面色彩丰富、文字较少")
        }
        if best.key == .work, !(matched[.work] ?? []).isEmpty, compactLength > 260 {
            reasonParts.append("以成段文字为主")
        }
        if reasonParts.isEmpty {
            reasonParts.append("画面内容与该相册最接近")
        }

        return ClassificationResult(
            category: best.key,
            confidence: confidence,
            reason: reasonParts.joined(separator: "；"),
            ocrText: String(cleaned.prefix(12_000))
        )
    }

    private static func tieBreakIndex(_ category: AlbumCategory) -> Int {
        switch category {
        case .code: 0
        case .chat: 1
        case .design: 2
        case .web: 3
        case .work: 4
        case .life: 5
        case .other: 6
        }
    }

    private static func occurrences(of needle: String, in haystack: String) -> Int {
        guard !needle.isEmpty else { return 0 }
        var count = 0
        var searchRange = haystack.startIndex..<haystack.endIndex
        while let range = haystack.range(of: needle, options: [], range: searchRange) {
            count += 1
            searchRange = range.upperBound..<haystack.endIndex
        }
        return count
    }
}
