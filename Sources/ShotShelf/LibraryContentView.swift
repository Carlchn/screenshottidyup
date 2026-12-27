import AppKit
import SwiftUI
import ShotShelfCore

struct LibraryContentView: View {
    let model: LibraryModel

    var body: some View {
        Group {
            switch model.phase {
            case .loading:
                LoadingLibraryView()
            case .ready:
                ReadyLibraryView(model: model)
            case .accessDenied:
                accessDeniedView
            case .failed(let message):
                failedView(message: message)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var accessDeniedView: some View {
        ScanIssuePanel(
            symbolName: "lock.shield.fill",
            tint: Theme.warning,
            tintSoft: Theme.warningSoft,
            title: "需要访问截图文件夹",
            message: "macOS 还没有允许截图册读取「\(model.effectiveSourceURL.lastPathComponent)」。\n请在 系统设置 › 隐私与安全性 › 文件与文件夹 中允许访问，然后回到这里。",
            path: model.effectiveSourceURL.path,
            primaryTitle: "打开系统设置",
            primarySymbol: "gearshape",
            primaryAction: { model.openPrivacySettings() },
            secondaryTitle: "重新检查",
            secondaryAction: { model.rescan(userInitiated: true) },
            tertiaryTitle: "选择其他文件夹…",
            tertiaryAction: { model.chooseSourceFolder() }
        )
    }

    private func failedView(message: String) -> some View {
        let isDefault = model.state.settings.sourcePath == LibrarySettings.defaultSourcePath
        return ScanIssuePanel(
            symbolName: "exclamationmark.triangle.fill",
            tint: Theme.danger,
            tintSoft: Theme.dangerSoft,
            title: "暂时打不开这个文件夹",
            message: message,
            path: model.effectiveSourceURL.path,
            primaryTitle: "重试",
            primarySymbol: "arrow.clockwise",
            primaryAction: { model.rescan(userInitiated: true) },
            secondaryTitle: "更换文件夹…",
            secondaryAction: { model.chooseSourceFolder() },
            tertiaryTitle: isDefault ? nil : "恢复默认桌面",
            tertiaryAction: isDefault ? nil : { model.restoreDefaultSourceFolder() }
        )
    }
}

// MARK: - Ready library

private struct ReadyLibraryView: View {
    let model: LibraryModel

    private let columns = [
        GridItem(
            .adaptive(minimum: Layout.gridMinimum, maximum: Layout.gridMaximum),
            spacing: Layout.gridSpacing,
            alignment: .top
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, Layout.contentHorizontalPadding)
                .padding(.top, 15)
                .padding(.bottom, 18)

            if model.visibleShots.isEmpty {
                EmptyLibraryView(model: model)
            } else {
                ScrollView(.vertical) {
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                        ForEach(model.visibleShots) { shot in
                            ShotTile(model: model, shot: shot)
                        }
                    }
                    .padding(.horizontal, Layout.contentHorizontalPadding)
                    .padding(.top, 2)
                    .padding(.bottom, 38)
                }
                .scrollBounceBehavior(.basedOnSize)
                .modifier(ShotDragContainerModifier(model: model))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            ScopeGlyph(symbolName: model.scopeSymbolName, tint: scopeTint, size: 46)

            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(model.scopeTitle)
                        .font(UIFonts.pageTitle)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Text(countText)
                        .font(UIFonts.smallMedium)
                        .foregroundStyle(model.hasActiveSearch ? Theme.accentText : Theme.inkSecondary)
                        .padding(.horizontal, 10)
                        .frame(height: 25)
                        .background {
                            Capsule(style: .continuous)
                                .fill(model.hasActiveSearch ? Theme.accentSoft : Theme.selectionFill)
                                .overlay {
                                    Capsule(style: .continuous)
                                        .stroke(
                                            model.hasActiveSearch
                                                ? Theme.accentGlow.opacity(0.50)
                                                : Theme.hairline,
                                            lineWidth: 1
                                        )
                                }
                        }
                        .fixedSize()
                        .contentTransition(.numericText())
                }

                Text(headerSubtitle)
                    .font(UIFonts.body)
                    .foregroundStyle(Theme.inkSecondary)
                    .lineLimit(2)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var scopeTint: Color {
        switch model.scope {
        case .smart(let category): Theme.categoryTint(category)
        case .all, .custom: Theme.accentText
        }
    }

    private var countText: String {
        if model.hasActiveSearch {
            return "找到 \(model.visibleShots.count) 张"
        }
        return "\(model.visibleShots.count) 张"
    }

    private var headerSubtitle: String {
        if model.hasActiveSearch {
            return "在当前相册中搜索「\(model.trimmedQuery)」 · 匹配文件名、相册名或识别文字"
        }
        return model.scopeSubtitle
    }
}

// MARK: - Thumbnail tile

private struct ShotTile: View {
    let model: LibraryModel
    let shot: Shot

    @State private var hovering = false
    @FocusState private var focused: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isSelected: Bool {
        model.selectedIDs.contains(shot.id)
    }

    private var actionIDs: Set<String> {
        if isSelected, model.selectedIDs.count > 1 {
            return model.selectedIDs
        }
        return [shot.id]
    }

    private var category: AlbumCategory {
        shot.effectiveCategory ?? .other
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            thumbnailSurface
            caption
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .contextMenu {
            Button {
                model.openShot(id: shot.id)
            } label: {
                Label("打开截图", systemImage: "arrow.up.forward.app")
            }

            Button {
                model.revealInFinder(ids: actionIDs)
            } label: {
                Label(
                    actionIDs.count > 1 ? "在访达中显示 \(actionIDs.count) 张" : "在访达中显示",
                    systemImage: "folder"
                )
            }

            Divider()

            Menu {
                organizeMenuItems(model: model, ids: actionIDs)
            } label: {
                Label("整理到", systemImage: "rectangle.stack.badge.plus")
            }

            if actionIDs.count == 1 {
                Button {
                    model.copyOCRText(shot.analysis?.ocrText ?? "")
                } label: {
                    Label("复制识别到的文字", systemImage: "doc.on.doc")
                }
                .disabled(shot.analysis?.ocrText.isEmpty ?? true)
            }
        }
    }

    private func handleTileClick(clearFocus: Bool = true) {
        let flags = NSEvent.modifierFlags
        let extends = flags.contains(.command) || flags.contains(.shift)
        model.select(shotID: shot.id, extending: extends)
        if clearFocus {
            // A pointer click should not leave a keyboard focus ring behind.
            focused = false
        }
    }

    private var thumbnailWell: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Layout.tileRadius, style: .continuous)
                .fill(Theme.slideBackdrop)

            RoundedRectangle(cornerRadius: Layout.tileRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Theme.slideSheen, Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            ShotThumbnailView(shot: shot)
                .padding(5)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.white.opacity(0.32), lineWidth: 0.8)
                }
        }
        .aspectRatio(4.0 / 3.0, contentMode: .fit)
    }

    private var thumbnailOutline: some View {
        RoundedRectangle(cornerRadius: Layout.tileRadius, style: .continuous)
            .stroke(
                isSelected ? Theme.selectionRing : (hovering ? Theme.hairlineStrong : Theme.hairline),
                lineWidth: isSelected ? 2.4 : 1
            )
    }

    @ViewBuilder
    private var selectionBadge: some View {
        if isSelected {
            ZStack {
                Circle()
                    .fill(Theme.accentFill)
                Image(systemName: "checkmark")
                    .font(.system(size: 9.5, weight: .heavy))
                    .foregroundStyle(Color.white)
            }
            .frame(width: 24, height: 24)
            .overlay {
                Circle()
                    .stroke(Color.white.opacity(0.86), lineWidth: 1.2)
            }
            .shadow(color: Color.black.opacity(0.22), radius: 7, x: 0, y: 3)
            .padding(9)
            .transition(.scale(scale: 0.72).combined(with: .opacity))
        }
    }

    private var thumbnailVisual: some View {
        thumbnailWell
            .clipShape(RoundedRectangle(cornerRadius: Layout.tileRadius, style: .continuous))
            .overlay {
                thumbnailOutline
            }
            .overlay(alignment: .topTrailing) {
                selectionBadge
            }
            .shadow(
                color: hovering ? Theme.hoverShadow : Theme.cardShadow,
                radius: hovering ? 24 : 14,
                x: 0,
                y: hovering ? 14 : 8
            )
            .scaleEffect(hovering && !reduceMotion ? 1.018 : 1)
            .animation(.snappy(duration: 0.24), value: hovering)
            .animation(.snappy(duration: 0.24), value: isSelected)
    }

    /// The thumbnail is deliberately not a `Button`. Since macOS 15, SwiftUI
    /// refuses to start a `.draggable` gesture attached to a Button, which made
    /// every drag on the old tile silently do nothing. A focusable surface with
    /// tap gestures keeps click, ⌘/⇧ selection, double-click, keyboard
    /// activation and VoiceOver actions, while the drag modifier can finally
    /// recognise its gesture.
    private var thumbnailSurface: some View {
        thumbnailVisual
        .contentShape(RoundedRectangle(cornerRadius: Layout.tileRadius, style: .continuous))
        .focusable()
        .focusEffectDisabled()
        .focused($focused)
        .modifier(ShotDragSourceModifier(shot: shot, actionIDs: actionIDs))
        .onTapGesture(count: 2) {
            model.openShot(id: shot.id)
        }
        .onTapGesture {
            handleTileClick()
        }
        .overlay {
            // Selection already draws the tile's strong teal ring. Showing the
            // keyboard focus ring on top of it produced two concentric green
            // outlines after a click, which looked like a ghosted selection.
            if focused, !isSelected {
                RoundedRectangle(cornerRadius: Layout.tileRadius + 4, style: .continuous)
                    .stroke(Theme.focusRing, lineWidth: 2)
                    .padding(-3)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(shot.fileName)，\(captionTitle)，\(UIFormat.shortDate(shot.modifiedAt))")
        .accessibilityValue(isSelected ? "已选中" : "")
        .accessibilityHint("单击选择，再次单击取消选择并查看详情，双击打开截图；可拖到左侧相册整理，或拖到其他应用")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : [.isButton])
        .accessibilityAction {
            handleTileClick()
        }
        .accessibilityAction(named: "打开截图") {
            model.openShot(id: shot.id)
        }
        .accessibilityAction(named: "在访达中显示") {
            model.revealInFinder(ids: actionIDs)
        }
        .onKeyPress(.return) {
            model.openShot(id: shot.id)
            return .handled
        }
        .onKeyPress(.space) {
            handleTileClick(clearFocus: false)
            return .handled
        }
    }

    private var analysisFailed: Bool {
        model.isAnalysisFailed(shot)
    }

    private var captionTitle: String {
        if let category = shot.effectiveCategory {
            return shot.isManuallyOrganized ? "\(category.title)，手动整理" : category.title
        }
        return analysisFailed ? "无法识别" : "正在识别"
    }

    private var caption: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(shot.fileName)
                .font(UIFonts.caption)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .truncationMode(.middle)
                .help(shot.fileName)

            HStack(spacing: 6) {
                if let category = shot.effectiveCategory {
                    Circle()
                        .fill(Theme.categoryTint(category))
                        .frame(width: 6.5, height: 6.5)
                    Text(category.title)
                        .font(UIFonts.small)
                        .foregroundStyle(Theme.inkSecondary)
                        .lineLimit(1)
                } else if analysisFailed {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(Theme.warning)
                    Text("无法识别")
                        .font(UIFonts.small)
                        .foregroundStyle(Theme.inkSecondary)
                } else {
                    Circle()
                        .fill(Theme.inkTertiary)
                        .frame(width: 6, height: 6)
                    Text("正在识别…")
                        .font(UIFonts.small)
                        .foregroundStyle(Theme.inkSecondary)
                }

                Spacer(minLength: 3)

                Text(UIFormat.shortDate(shot.modifiedAt))
                    .font(UIFonts.small)
                    .foregroundStyle(Theme.inkTertiary)
                    .lineLimit(1)
                    .layoutPriority(-1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Empty states

private struct EmptyLibraryView: View {
    let model: LibraryModel

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 18)

            EmptyIllustration(kind: illustrationKind)
                .padding(.bottom, 4)

            Text(title)
                .font(UIFonts.emptyTitle)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.bottom, 9)

            Text(message)
                .font(UIFonts.body)
                .foregroundStyle(Theme.inkSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3.5)
                .frame(maxWidth: 470)
                .fixedSize(horizontal: false, vertical: true)

            actions
                .padding(.top, 22)

            if let hint {
                Text(hint)
                    .font(UIFonts.small)
                    .foregroundStyle(Theme.inkTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 14)
                    .frame(maxWidth: 410)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 30)
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var illustrationKind: EmptyIllustration.Kind {
        if model.hasActiveSearch { return .search }
        switch model.scope {
        case .all: return .all
        case .smart(let category): return .smart(category)
        case .custom: return .custom
        }
    }

    private var title: String {
        if model.hasActiveSearch {
            return "没有找到匹配的截图"
        }
        switch model.scope {
        case .all:
            return "还没有发现截图"
        case .smart(let category):
            return "「\(category.title)」还是空的"
        case .custom:
            return "把截图放进「\(model.scopeTitle)」"
        }
    }

    private var message: String {
        if model.hasActiveSearch {
            return "在当前相册中没有找到包含「\(model.trimmedQuery)」的文件名或识别文字。\n试试更短的关键词，或切换到「全部截图」再搜索。"
        }
        switch model.scope {
        case .all:
            return "在「\(model.effectiveSourceURL.lastPathComponent)」里截图后，它会自动出现在这里。\n截图册只负责整理，不会移动或修改原文件。"
        case .smart(let category):
            return "把截图拖到左侧的「\(category.title)」，\n或先在「全部截图」里选中截图，再用检查器的「整理到」。"
        case .custom:
            return "在「全部截图」里把一张或多张截图拖到左侧的这个相册；\n也可以选中截图后，在右侧检查器里选择「整理到」。"
        }
    }

    @ViewBuilder
    private var actions: some View {
        if model.hasActiveSearch {
            Button("清除搜索") {
                model.query = ""
            }
            .glassButton(prominent: true)
        } else {
            switch model.scope {
            case .all:
                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        Button {
                            model.rescan(userInitiated: true)
                        } label: {
                            Label("立即检查", systemImage: "arrow.clockwise")
                        }
                        .glassButton(prominent: true)

                        Button("选择文件夹…") {
                            model.chooseSourceFolder()
                        }
                        .glassButton()
                    }

                    LinkTextButton(title: "把这个文件夹里的全部图片也列出来") {
                        model.setIncludeAllImages(true)
                    }
                }
            case .smart, .custom:
                Button("查看全部截图") {
                    model.selectScope(.all)
                }
                .glassButton(prominent: true)
            }
        }
    }

    private var hint: String? {
        guard !model.hasActiveSearch else { return nil }
        if case .all = model.scope {
            return "默认只列出文件名像截图的图片；打开设置可改为列出文件夹里的所有图片。"
        }
        return nil
    }
}

/// Three translucent screen panes suspended over a neutral light pool. Pure geometry;
/// no illustration, stock art, or emoji is shipped for empty states.
private struct EmptyIllustration: View {
    enum Kind {
        case search
        case all
        case smart(AlbumCategory)
        case custom
    }

    let kind: Kind

    private var accentTint: Color {
        switch kind {
        case .search, .all, .custom: Theme.accentText
        case .smart(let category): Theme.categoryTint(category)
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Theme.ambientLight.opacity(0.62), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 92
                    )
                )
                .frame(width: 196, height: 196)
                .blur(radius: 10)

            floatingPane(
                width: 108,
                height: 78,
                rotation: -13,
                offset: CGSize(width: -34, height: 12),
                colors: [Theme.slideBackdrop, Theme.insetFill]
            )

            floatingPane(
                width: 116,
                height: 84,
                rotation: 10,
                offset: CGSize(width: 34, height: 10),
                colors: [Theme.accentSoft, Theme.slideBackdrop]
            )

            frontPane

            badge
                .offset(x: 73, y: 47)
        }
        .frame(width: 224, height: 152)
        .accessibilityHidden(true)
    }

    private var frontPane: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 5) {
                Circle()
                    .fill(accentTint)
                    .frame(width: 7, height: 7)
                RoundedRectangle(cornerRadius: 2.5)
                    .fill(Theme.inkTertiary.opacity(0.55))
                    .frame(width: 28, height: 4.5)
            }

            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Theme.insetFillStrong, Theme.slideBackdrop],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(Theme.inkTertiary.opacity(0.50))
                    .frame(width: 46, height: 5)
                    .offset(x: -19, y: -7)

                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(Theme.inkTertiary.opacity(0.30))
                    .frame(width: 66, height: 4.5)
                    .offset(x: -9, y: 6)

                Circle()
                    .fill(accentTint.opacity(0.88))
                    .frame(width: 16, height: 16)
                    .offset(x: 31, y: -12)
            }
            .frame(width: 102, height: 48)

            HStack(spacing: 5) {
                RoundedRectangle(cornerRadius: 2.5)
                    .fill(Theme.inkTertiary.opacity(0.56))
                    .frame(width: 56, height: 5)
                RoundedRectangle(cornerRadius: 2.5)
                    .fill(Theme.inkTertiary.opacity(0.32))
                    .frame(width: 26, height: 5)
            }
        }
        .padding(13)
        .frame(width: 134, height: 98, alignment: .topLeading)
        .background {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Theme.glassOpaqueFill.opacity(0.72))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Theme.slideSheen, Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Theme.glassRim, Theme.glassRimSoft],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: Theme.cardShadow, radius: 16, x: 0, y: 10)
        .rotationEffect(.degrees(-2))
        .offset(y: -5)
    }

    @ViewBuilder
    private var badge: some View {
        ZStack {
            switch kind {
            case .search:
                Circle().fill(Theme.ink)
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.stageTop)
            case .all:
                Circle().fill(Theme.ink)
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.stageTop)
            case .custom:
                Circle().fill(Theme.ink)
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.stageTop)
            case .smart(let category):
                Circle().fill(Theme.glassOpaqueFill.opacity(0.95))
                Circle().stroke(accentTint.opacity(0.8), lineWidth: 1.5)
                Image(systemName: category.symbolName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(accentTint)
            }
        }
        .frame(width: 40, height: 40)
        .shadow(color: Theme.cardShadow, radius: 10, x: 0, y: 5)
    }

    private func floatingPane(
        width: CGFloat,
        height: CGFloat,
        rotation: Double,
        offset: CGSize,
        colors: [Color]
    ) -> some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: width, height: height)
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(Theme.glassRim, lineWidth: 1)
            }
            .overlay(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(Theme.inkTertiary.opacity(0.38))
                    .frame(width: width * 0.38, height: 4.5)
                    .padding(12)
            }
            .shadow(color: Theme.cardShadow, radius: 12, x: 0, y: 7)
            .rotationEffect(.degrees(rotation))
            .offset(offset)
            .opacity(0.92)
    }
}

// MARK: - Loading skeleton

private struct LoadingLibraryView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dimmed = false

    private let columns = [
        GridItem(
            .adaptive(minimum: Layout.gridMinimum, maximum: Layout.gridMaximum),
            spacing: Layout.gridSpacing,
            alignment: .top
        )
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(Theme.insetFillStrong)
                    .frame(width: 46, height: 46)
                    .overlay {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .stroke(Theme.hairline, lineWidth: 1)
                    }
                VStack(alignment: .leading, spacing: 9) {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(Theme.insetFillStrong)
                        .frame(width: 184, height: 26)
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Theme.insetFill)
                        .frame(width: 330, height: 13)
                }
            }
            .padding(.horizontal, Layout.contentHorizontalPadding)
            .padding(.top, 15)
            .padding(.bottom, 22)

            ScrollView(.vertical) {
                LazyVGrid(columns: columns, alignment: .leading, spacing: 22) {
                    ForEach(0..<12, id: \.self) { _ in
                        SkeletonTile()
                    }
                }
                .padding(.horizontal, Layout.contentHorizontalPadding)
                .padding(.bottom, 34)
            }
            .scrollDisabled(true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .opacity(dimmed ? 0.60 : 1)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.15).repeatForever(autoreverses: true)) {
                dimmed = true
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("正在查看文件夹")
    }
}

private struct SkeletonTile: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            RoundedRectangle(cornerRadius: Layout.tileRadius, style: .continuous)
                .fill(Theme.insetFill)
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Theme.slideBackdrop)
                        .padding(6)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: Layout.tileRadius, style: .continuous)
                        .stroke(Theme.hairline, lineWidth: 1)
                }
                .aspectRatio(4.0 / 3.0, contentMode: .fit)
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Theme.insetFillStrong)
                .frame(width: 118, height: 11)
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(Theme.insetFill)
                .frame(width: 74, height: 9)
        }
    }
}

// MARK: - Permission / scan failure

private struct ScanIssuePanel: View {
    let symbolName: String
    let tint: Color
    let tintSoft: Color
    let title: String
    let message: String
    let path: String
    let primaryTitle: String
    let primarySymbol: String
    let primaryAction: () -> Void
    let secondaryTitle: String
    let secondaryAction: () -> Void
    let tertiaryTitle: String?
    let tertiaryAction: (() -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 22)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Theme.ambientLight.opacity(0.62), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 76
                        )
                    )
                    .frame(width: 152, height: 152)
                    .blur(radius: 6)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [tintSoft, tintSoft.opacity(0.58)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 76, height: 76)
                    .overlay {
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [Theme.glassRim, Theme.glassRimSoft],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    }
                    .shadow(color: Theme.cardShadow, radius: 20, x: 0, y: 10)

                Image(systemName: symbolName)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(tint)
            }
            .frame(width: 120, height: 110)
            .padding(.bottom, 4)
            .accessibilityHidden(true)

            Text(title)
                .font(UIFonts.emptyTitle)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.bottom, 9)

            Text(message)
                .font(UIFonts.body)
                .foregroundStyle(Theme.inkSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3.5)
                .frame(maxWidth: 500)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 17)

            HStack(spacing: 8) {
                Image(systemName: "folder")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.inkTertiary)
                    .accessibilityHidden(true)
                Text(path)
                    .font(UIFonts.small)
                    .foregroundStyle(Theme.inkSecondary)
                    .lineLimit(2)
                    .truncationMode(.middle)
                    .textSelection(.enabled)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 38)
            .background {
                Capsule(style: .continuous)
                    .fill(Theme.insetFill)
                    .overlay {
                        Capsule(style: .continuous)
                            .stroke(Theme.hairline, lineWidth: 1)
                    }
            }
            .frame(maxWidth: 500)
            .padding(.bottom, 20)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("当前文件夹，\(path)")

            HStack(spacing: 10) {
                Button {
                    primaryAction()
                } label: {
                    Label(primaryTitle, systemImage: primarySymbol)
                }
                .glassButton(prominent: true)

                Button(secondaryTitle) {
                    secondaryAction()
                }
                .glassButton()
            }

            if let tertiaryTitle, let tertiaryAction {
                LinkTextButton(title: tertiaryTitle) {
                    tertiaryAction()
                }
                .padding(.top, 14)
            }

            Spacer(minLength: 34)
        }
        .padding(.horizontal, 30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
