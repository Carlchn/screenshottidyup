import SwiftUI
import ShotShelfCore

struct InspectorView: View {
    let model: LibraryModel

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Text("检查器")
                    .font(UIFonts.sectionLabel)
                    .tracking(0.8)
                    .foregroundStyle(Theme.inkTertiary)
                Spacer(minLength: 0)
                IconButton(
                    systemName: "xmark",
                    help: "关闭检查器",
                    useGlass: false,
                    size: 30,
                    iconSize: 11.5
                ) {
                    model.inspectorPresented = false
                }
            }
            .padding(.leading, 20)
            .padding(.trailing, 10)
            .frame(height: 48)

            Rectangle()
                .fill(Theme.hairline)
                .frame(height: 1)

            if model.selectedShots.count > 1 {
                MultiSelectionInspector(model: model)
                    .id("multi-\(model.selectedShots.count)")
            } else if let shot = model.selectedShot {
                SingleShotInspector(model: model, shot: shot)
                    .id(shot.id)
            } else {
                NoSelectionInspector()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct SingleShotInspector: View {
    let model: LibraryModel
    let shot: Shot

    @State private var expandedOCR = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var tint: Color {
        Theme.categoryTint(shot.effectiveCategory ?? .other)
    }

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 0) {
                preview
                    .padding(.horizontal, 20)
                    .padding(.top, 18)

                identity
                    .padding(.horizontal, 20)
                    .padding(.top, 14)

                sectionDivider
                    .padding(.top, 17)

                classificationSection
                    .padding(.horizontal, 20)
                    .padding(.top, 15)

                actionSection
                    .padding(.horizontal, 20)
                    .padding(.top, 17)

                sectionDivider
                    .padding(.top, 19)

                fileInfoSection
                    .padding(.horizontal, 20)
                    .padding(.top, 15)

                sectionDivider
                    .padding(.top, 17)

                ocrSection
                    .padding(.horizontal, 20)
                    .padding(.top, 15)

                privacyFootnote
                    .padding(.horizontal, 20)
                    .padding(.top, 21)
                    .padding(.bottom, 24)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var preview: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Theme.slideBackdrop, Theme.previewBackdrop],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            ShotThumbnailView(shot: shot, maxPixel: 960)
                .padding(6)
                .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        }
        .aspectRatio(4.0 / 3.0, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Theme.glassRim, Theme.hairline],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: Theme.cardShadow, radius: 16, x: 0, y: 10)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("截图预览，\(shot.fileName)")
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(shot.fileName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)

            HStack(spacing: 7) {
                if let category = shot.effectiveCategory {
                    Circle()
                        .fill(tint)
                        .frame(width: 7.5, height: 7.5)
                    Text(category.title)
                        .font(UIFonts.smallMedium)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                } else {
                    Circle()
                        .fill(Theme.inkTertiary)
                        .frame(width: 7, height: 7)
                    Text(model.isAnalysisFailed(shot) ? "无法识别" : "正在识别")
                        .font(UIFonts.smallMedium)
                        .foregroundStyle(Theme.ink)
                }

                Spacer(minLength: 4)

                Text(categoryStatus)
                    .font(UIFonts.small)
                    .foregroundStyle(Theme.inkSecondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 11)
            .frame(height: 30)
            .background {
                Capsule(style: .continuous)
                    .fill(Theme.insetFillStrong)
                    .overlay {
                        Capsule(style: .continuous)
                            .stroke(Theme.hairline, lineWidth: 1)
                    }
            }
        }
    }

    private var categoryStatus: String {
        if shot.isManuallyOrganized {
            return "手动整理"
        }
        guard let analysis = shot.analysis else {
            return model.isAnalysisFailed(shot) ? "无法读取" : "分析中…"
        }
        if analysis.category == .other {
            return "线索不足"
        }
        return "自动 · \(UIFormat.percent(analysis.confidence))"
    }

    private var classificationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeading(text: "自动归类依据")

            if let analysis = shot.analysis {
                Text(analysis.reason)
                    .font(UIFonts.body)
                    .foregroundStyle(Theme.inkSecondary)
                    .lineSpacing(2.5)
                    .fixedSize(horizontal: false, vertical: true)

                if shot.isManuallyOrganized {
                    Text("你已手动整理；自动判断为「\(analysis.category.title)」。")
                        .font(UIFonts.small)
                        .foregroundStyle(Theme.inkTertiary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else if model.isAnalysisFailed(shot) {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(Theme.warning)
                        .padding(.top, 1.5)
                    Text("打不开这张图片的画面内容，可能是文件损坏或格式不受支持。你仍可手动整理它。")
                        .font(UIFonts.body)
                        .foregroundStyle(Theme.inkSecondary)
                        .lineSpacing(2.5)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                HStack(spacing: 7) {
                    ProgressView()
                        .controlSize(.small)
                        .scaleEffect(0.7)
                        .frame(width: 14, height: 14)
                        .tint(Theme.accentText)
                    Text("正在读取画面文字并判断相册…")
                        .font(UIFonts.body)
                        .foregroundStyle(Theme.inkSecondary)
                }
            }
        }
    }

    private var actionSection: some View {
        VStack(spacing: 9) {
            HStack(spacing: 8) {
                Button {
                    model.revealInFinder(ids: [shot.id])
                } label: {
                    Label("在访达中显示", systemImage: "folder")
                }
                .glassButton(prominent: true)
                .help("只选中原文件，不移动或复制它")

                Button {
                    model.openShot(id: shot.id)
                } label: {
                    Label("打开", systemImage: "arrow.up.forward.app")
                }
                .glassButton()
                .help("用系统默认应用打开原截图")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            OrganizeMenuButton(model: model, ids: [shot.id])
        }
    }

    private var fileInfoSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeading(text: "文件信息")

            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 8) {
                infoRow("位置", value: model.effectiveSourceURL.lastPathComponent)
                    .help(model.effectiveSourceURL.path)
                infoRow("尺寸", value: shot.dimensionsText, numeric: true)
                infoRow("大小", value: "\(shot.fileSizeText) · \(shot.formatText)")
                infoRow("修改时间", value: UIFormat.longDate(shot.modifiedAt))
            }
        }
    }

    private func infoRow(_ label: String, value: String, numeric: Bool = false) -> some View {
        GridRow(alignment: .firstTextBaseline) {
            Text(label)
                .font(UIFonts.small)
                .foregroundStyle(Theme.inkTertiary)
                .frame(width: 46, alignment: .leading)
                .gridColumnAlignment(.leading)
            Text(value)
                .font(numeric ? .system(size: 12, weight: .regular).monospacedDigit() : .system(size: 12))
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
                .truncationMode(.middle)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var ocrSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                SectionHeading(text: "画面文字")
                Spacer(minLength: 0)
                if let text = shot.analysis?.ocrText, !text.isEmpty {
                    LinkTextButton(title: "复制", systemImage: "doc.on.doc") {
                        model.copyOCRText(text)
                    }
                    .help("复制识别到的全部文字")
                }
            }

            if let analysis = shot.analysis {
                if analysis.ocrText.isEmpty {
                    Text("这张截图里没有识别到文字。")
                        .font(UIFonts.body)
                        .foregroundStyle(Theme.inkSecondary)
                } else {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(analysis.ocrText)
                            .font(.system(size: 11.5))
                            .foregroundStyle(Theme.inkSecondary)
                            .lineSpacing(3)
                            .lineLimit(expandedOCR ? nil : 9)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)

                        if analysis.ocrText.count > 150 {
                            LinkTextButton(title: expandedOCR ? "收起" : "展开全部") {
                                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                                    expandedOCR.toggle()
                                }
                            }
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        RoundedRectangle(cornerRadius: 15, style: .continuous)
                            .fill(Theme.insetFill)
                            .overlay {
                                RoundedRectangle(cornerRadius: 15, style: .continuous)
                                    .stroke(Theme.hairline, lineWidth: 1)
                            }
                    }

                    Text("画面文字也用于顶部搜索。")
                        .font(UIFonts.small)
                        .foregroundStyle(Theme.inkTertiary)
                }
            } else if model.isAnalysisFailed(shot) {
                Text("无法读取文字。")
                    .font(UIFonts.body)
                    .foregroundStyle(Theme.inkSecondary)
            } else {
                Text("正在识别画面文字…")
                    .font(UIFonts.body)
                    .foregroundStyle(Theme.inkSecondary)
            }
        }
    }

    private var privacyFootnote: some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "lock")
                .font(.system(size: 9.5, weight: .semibold))
                .foregroundStyle(Theme.inkTertiary)
                .padding(.top, 2)
                .accessibilityHidden(true)
            Text("相册归属只记在本机，这张原图没有被移动或改动。")
                .font(UIFonts.small)
                .foregroundStyle(Theme.inkTertiary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var sectionDivider: some View {
        Rectangle()
            .fill(Theme.hairline)
            .frame(height: 1)
            .padding(.horizontal, 20)
    }
}

private struct MultiSelectionInspector: View {
    let model: LibraryModel

    private var count: Int { model.selectedShots.count }

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 44)

            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Theme.slideBackdrop, Theme.accentSoft.opacity(0.72)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 92, height: 70)
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Theme.glassRim, lineWidth: 1)
                    }
                    .rotationEffect(.degrees(-9))
                    .offset(x: -10, y: 4)

                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.glassOpaqueFill.opacity(0.74))
                    .frame(width: 90, height: 68)
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Theme.slideSheen, Color.clear],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(Theme.glassRim, lineWidth: 1)
                    }
                    .shadow(color: Theme.cardShadow, radius: 14, x: 0, y: 8)
                    .rotationEffect(.degrees(5))
                    .offset(x: 8, y: -3)

                Image(systemName: "photo.on.rectangle.angled")
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(Theme.ink)
                    .offset(x: 6, y: -3)

                Text("\(count)")
                    .font(.system(size: 12, weight: .bold).monospacedDigit())
                    .foregroundStyle(Color.white)
                    .frame(minWidth: 25, minHeight: 25)
                    .background {
                        Circle()
                            .fill(Theme.accentFill)
                    }
                    .overlay {
                        Circle().stroke(Color.white.opacity(0.8), lineWidth: 1)
                    }
                    .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 3)
                    .offset(x: 37, y: 27)
            }
            .padding(.bottom, 20)
            .accessibilityHidden(true)

            Text("已选择 \(count) 张截图")
                .font(UIFonts.inspectorTitle)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.bottom, 8)

            Text("把截图拖到左侧的任意相册，\n或用下面的菜单一次整理。")
                .font(UIFonts.body)
                .foregroundStyle(Theme.inkSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.bottom, 22)

            OrganizeMenuButton(model: model, ids: model.selectedIDs)
                .padding(.horizontal, 20)

            Button("取消选择") {
                model.clearSelection()
            }
            .glassButton()
            .padding(.top, 12)

            Text("按住 ⌘ 点击缩略图，可以继续加选或取消单张。")
                .font(UIFonts.small)
                .foregroundStyle(Theme.inkTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
                .padding(.top, 18)

            Spacer(minLength: 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private struct NoSelectionInspector: View {
    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 52)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Theme.ambientLight.opacity(0.58), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 58
                        )
                    )
                    .frame(width: 116, height: 116)
                    .blur(radius: 5)

                Circle()
                    .fill(Theme.insetFill)
                    .overlay {
                        Circle()
                            .stroke(Theme.hairline, lineWidth: 1)
                    }
                Image(systemName: "photo")
                    .font(.system(size: 23, weight: .regular))
                    .foregroundStyle(Theme.inkSecondary)
            }
            .frame(width: 68, height: 68)
            .padding(.bottom, 20)
            .accessibilityHidden(true)

            Text("选择一张截图")
                .font(UIFonts.inspectorTitle)
                .foregroundStyle(Theme.ink)
                .padding(.bottom, 8)

            Text("单击任意截图，在这里查看原图、\n分类依据和识别文字。")
                .font(UIFonts.body)
                .foregroundStyle(Theme.inkSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)

            Spacer(minLength: 24)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct SectionHeading: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 11.5, weight: .semibold))
            .tracking(0.3)
            .foregroundStyle(Theme.inkSecondary)
    }
}

private struct OrganizeMenuButton: View {
    let model: LibraryModel
    let ids: Set<String>

    @State private var hovering = false
    @State private var presenting = false
    @FocusState private var focused: Bool

    var body: some View {
        Button {
            presenting.toggle()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.stack.badge.plus")
                    .font(.system(size: 12.5, weight: .semibold))
                Text("整理到…")
                    .font(UIFonts.control)
                Spacer(minLength: 6)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Theme.inkSecondary)
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 38)
            .background {
                Capsule(style: .continuous)
                    .fill(hovering ? Theme.selectionFill : Theme.insetFill)
                    .overlay {
                        Capsule(style: .continuous)
                            .stroke(hovering ? Theme.hairlineStrong : Theme.hairline, lineWidth: 1)
                    }
            }
            .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(PressScaleButtonStyle(pressedScale: 0.985))
        .focused($focused)
        .overlay {
            if focused {
                Capsule(style: .continuous)
                    .stroke(Theme.focusRing, lineWidth: 2)
                    .padding(-2)
            }
        }
        .frame(maxWidth: .infinity)
        .onHover { hovering = $0 }
        .help("移到其他智能相册，或加入自建相册")
        .accessibilityLabel("整理到其他相册")
        .popover(isPresented: $presenting, arrowEdge: .leading) {
            OrganizePopoverView(model: model, ids: ids) {
                presenting = false
            }
        }
    }
}

private struct OrganizePopoverView: View {
    let model: LibraryModel
    let ids: Set<String>
    let dismiss: () -> Void

    private var selectedShots: [Shot] {
        model.shots.filter { ids.contains($0.id) }
    }

    private var currentCategory: AlbumCategory? {
        let categories = Set(selectedShots.compactMap(\.effectiveCategory))
        guard categories.count == 1, selectedShots.count == ids.count else { return nil }
        return categories.first
    }

    private var hasManualOverride: Bool {
        selectedShots.contains { $0.overrideCategory != nil }
    }

    private var currentCustomAlbum: UserAlbum? {
        guard case .custom(let id) = model.scope else { return nil }
        return model.state.customAlbums.first(where: { $0.id == id })
    }

    private var canRemoveFromCurrentAlbum: Bool {
        guard let album = currentCustomAlbum else { return false }
        return ids.contains { model.state.contains(shotID: $0, in: album.id) }
    }

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 2) {
                sectionLabel("智能相册")

                ForEach(AlbumCategory.smartOrder) { category in
                    PopoverOptionRow(
                        title: category.title,
                        symbolName: category.symbolName,
                        isChecked: currentCategory == category
                    ) {
                        model.organize(ids: ids, to: .smart(category))
                        dismiss()
                    }
                }

                if !model.state.customAlbums.isEmpty {
                    Rectangle()
                        .fill(Theme.hairline)
                        .frame(height: 1)
                        .padding(.vertical, 7)

                    sectionLabel("我的相册")

                    ForEach(model.state.customAlbums) { album in
                        let allMembers = !ids.isEmpty
                            && ids.allSatisfy { model.state.contains(shotID: $0, in: album.id) }
                        PopoverOptionRow(
                            title: album.name,
                            symbolName: allMembers ? "checkmark" : "plus",
                            isChecked: allMembers
                        ) {
                            model.organize(ids: ids, to: .custom(album.id))
                            dismiss()
                        }
                    }
                }

                if hasManualOverride || canRemoveFromCurrentAlbum {
                    Rectangle()
                        .fill(Theme.hairline)
                        .frame(height: 1)
                        .padding(.vertical, 7)

                    if hasManualOverride {
                        PopoverOptionRow(
                            title: "恢复自动分类",
                            symbolName: "arrow.uturn.backward",
                            isChecked: false
                        ) {
                            model.restoreAutomatic(ids: ids)
                            dismiss()
                        }
                    }

                    if canRemoveFromCurrentAlbum, let album = currentCustomAlbum {
                        PopoverOptionRow(
                            title: "从「\(album.name)」移除",
                            symbolName: "rectangle.stack.badge.minus",
                            isChecked: false,
                            isDestructive: true
                        ) {
                            model.removeFromCustomAlbum(ids: ids, albumID: album.id)
                            dismiss()
                        }
                    }
                }
            }
            .padding(10)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(width: 252)
        .frame(maxHeight: 440)
        .background(Theme.glassOpaqueFill.opacity(0.92))
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .font(UIFonts.sectionLabel)
            .tracking(0.5)
            .foregroundStyle(Theme.inkTertiary)
            .padding(.horizontal, 8)
            .padding(.top, 4)
            .padding(.bottom, 4)
    }
}

private struct PopoverOptionRow: View {
    let title: String
    let symbolName: String
    let isChecked: Bool
    var isDestructive: Bool = false
    let action: () -> Void

    @State private var hovering = false
    @FocusState private var focused: Bool

    private var foreground: Color {
        isDestructive ? Theme.danger : Theme.ink
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: symbolName)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(isDestructive ? Theme.danger : Theme.inkSecondary)
                    .frame(width: 18)
                Text(title)
                    .font(UIFonts.body)
                    .foregroundStyle(foreground)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer(minLength: 8)
                if isChecked {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Theme.accentText)
                }
            }
            .padding(.horizontal, 9)
            .frame(height: 33)
            .background {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(hovering ? Theme.accentSoft : Color.clear)
            }
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .focused($focused)
        .overlay {
            if focused {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.focusRing, lineWidth: 2)
                    .padding(-1)
            }
        }
        .onHover { hovering = $0 }
        .accessibilityLabel(isChecked ? "\(title)，当前" : title)
    }
}
