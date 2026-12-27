import SwiftUI
import ShotShelfCore

struct SidebarView: View {
    let model: LibraryModel
    @State private var albumPendingDeletion: UserAlbum?

    var body: some View {
        VStack(spacing: 0) {
            brandHeader

            ScrollView(.vertical) {
                VStack(alignment: .leading, spacing: 3) {
                    SidebarRow(
                        model: model,
                        scope: .all,
                        title: "全部截图",
                        icon: "square.grid.2x2",
                        tint: nil,
                        count: model.count(for: .all),
                        helpText: nil
                    )

                    SidebarSectionLabel(title: "智能相册")

                    ForEach(AlbumCategory.smartOrder) { category in
                        SidebarRow(
                            model: model,
                            scope: .smart(category),
                            title: category.title,
                            icon: nil,
                            tint: Theme.categoryTint(category),
                            count: model.count(for: .smart(category)),
                            helpText: "把截图拖到这里，归入「\(category.title)」"
                        )
                    }

                    customAlbumsHeader

                    if model.state.customAlbums.isEmpty {
                        Text("点 + 新建相册，\n再把截图拖进来。")
                            .font(UIFonts.small)
                            .foregroundStyle(Theme.inkSecondary)
                            .lineSpacing(2)
                            .padding(.horizontal, 12)
                            .padding(.top, 3)
                            .padding(.bottom, 8)
                            .accessibilityLabel("还没有自建相册。点加号新建相册，再把截图拖进来。")
                    } else {
                        ForEach(model.state.customAlbums) { album in
                            SidebarRow(
                                model: model,
                                scope: .custom(album.id),
                                title: album.name,
                                icon: "rectangle.stack",
                                tint: nil,
                                count: model.count(for: .custom(album.id)),
                                helpText: "把截图拖到这里，加入「\(album.name)」"
                            )
                            .contextMenu {
                                Button {
                                    model.beginRenamingAlbum(album)
                                } label: {
                                    Label("重命名…", systemImage: "pencil")
                                }
                                Divider()
                                Button(role: .destructive) {
                                    albumPendingDeletion = album
                                } label: {
                                    Label("删除相册…", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .scrollBounceBehavior(.basedOnSize)

            privacyFooter
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain)
        .confirmationDialog(
            "删除相册「\(albumPendingDeletion?.name ?? "")」？",
            isPresented: Binding(
                get: { albumPendingDeletion != nil },
                set: { if !$0 { albumPendingDeletion = nil } }
            ),
            titleVisibility: .visible,
            presenting: albumPendingDeletion
        ) { album in
            Button("删除相册", role: .destructive) {
                albumPendingDeletion = nil
                model.deleteCustomAlbum(album)
            }
            Button("取消", role: .cancel) {
                albumPendingDeletion = nil
            }
        } message: { album in
            Text("相册里的 \(model.count(for: .custom(album.id))) 张截图不会被删除，仍留在原处和「全部截图」中。")
        }
    }

    private var brandHeader: some View {
        HStack(spacing: 11) {
            BrandMark()
            VStack(alignment: .leading, spacing: 1) {
                Text("截图册")
                    .font(UIFonts.brand)
                    .foregroundStyle(Theme.ink)
                Text("桌面截图 · 光学整理")
                    .font(UIFonts.small)
                    .foregroundStyle(Theme.inkSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.top, 20)
        .padding(.bottom, 14)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var customAlbumsHeader: some View {
        HStack(spacing: 4) {
            Text("我的相册")
                .font(UIFonts.sectionLabel)
                .tracking(0.7)
                .foregroundStyle(Theme.inkTertiary)
            Spacer(minLength: 0)
            SidebarAddButton {
                model.beginCreatingAlbum()
            }
        }
        .padding(.leading, 12)
        .padding(.trailing, 4)
        .padding(.top, 18)
        .padding(.bottom, 7)
    }

    private var privacyFooter: some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Theme.accentSoft)
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.accentText)
            }
            .frame(width: 28, height: 28)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text("只整理，不改文件")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                Text("桌面原图保持原位\n相册记录只保存在本机")
                    .font(UIFonts.small)
                    .foregroundStyle(Theme.inkSecondary)
                    .lineSpacing(2)
            }
            Spacer(minLength: 0)
        }
        .padding(11)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Theme.insetFill)
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Theme.hairline, lineWidth: 1)
                }
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
        .padding(.bottom, 14)
        .accessibilityElement(children: .combine)
    }
}

private struct SidebarAddButton: View {
    let action: () -> Void
    @State private var hovering = false
    @FocusState private var focused: Bool

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 27, height: 27)
                .background {
                    Circle()
                        .fill(hovering ? Theme.selectionFill : Theme.insetFill)
                        .overlay {
                            Circle()
                                .stroke(hovering ? Theme.hairlineStrong : Theme.hairline, lineWidth: 1)
                        }
                }
                .contentShape(Circle())
        }
        .buttonStyle(PressScaleButtonStyle())
        .focused($focused)
        .overlay {
            if focused {
                Circle()
                    .stroke(Theme.focusRing, lineWidth: 2)
                    .padding(-2.5)
            }
        }
        .onHover { hovering = $0 }
        .help("新建相册")
        .accessibilityLabel("新建相册")
    }
}

private struct SidebarRow: View {
    let model: LibraryModel
    let scope: SidebarScope
    let title: String
    let icon: String?
    let tint: Color?
    let count: Int
    let helpText: String?

    @State private var hovering = false
    @State private var isDropTargeted = false
    @FocusState private var focused: Bool

    private var isSelected: Bool { model.scope == scope }
    private var isHighlighted: Bool { isSelected || isDropTargeted }
    private var destination: OrganizeDestination? { scope.destination }
    private var isSmartDestination: Bool {
        if case .smart = destination { return true }
        return false
    }

    var body: some View {
        Button {
            model.selectScope(scope)
        } label: {
            HStack(spacing: 0) {
                leadingMark
                    .frame(width: 20, height: 20)
                    .padding(.trailing, 8)

                Text(title)
                    .font(.system(size: 13.5, weight: isHighlighted ? .semibold : .medium))
                    .lineLimit(1)
                    .truncationMode(.tail)

                Spacer(minLength: 6)

                if isDropTargeted {
                    Image(systemName: isSmartDestination ? "arrow.right.circle.fill" : "plus.circle.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.accentText)
                        .padding(.trailing, 6)
                        .transition(.scale(scale: 0.7).combined(with: .opacity))
                }

                Text("\(count)")
                    .font(UIFonts.count)
                    .foregroundStyle(isHighlighted ? Theme.ink : Theme.inkSecondary)
                    .padding(.horizontal, 8)
                    .frame(minWidth: 28, minHeight: 23)
                    .background {
                        Capsule(style: .continuous)
                            .fill(isHighlighted ? Theme.insetFillStrong : Theme.insetFill)
                    }
                    .contentTransition(.numericText())
            }
            .foregroundStyle(isHighlighted ? Theme.ink : Theme.sidebarText)
            .padding(.horizontal, 11)
            .frame(height: 38)
            .background(rowBackground)
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .focused($focused)
        .overlay {
            if focused {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Theme.focusRing, lineWidth: 2)
                    .padding(-2)
            }
        }
        .onHover { hovering = $0 }
        .dropDestination(for: ShotDragItem.self) { payloads, _ in
            guard let destination else { return false }
            let ids = Set(payloads.flatMap(\.ids))
            guard !ids.isEmpty else { return false }
            model.organize(ids: ids, to: destination)
            return true
        } isTargeted: { targeted in
            isDropTargeted = targeted && destination != nil
        }
        .animation(.snappy(duration: 0.22), value: isDropTargeted)
        .animation(.snappy(duration: 0.22), value: isSelected)
        .help(helpText ?? "")
        .accessibilityLabel("\(title)，\(count) 张截图")
        .accessibilityValue(isSelected ? "当前相册" : "")
        .accessibilityHint(helpText ?? "打开这个相册")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    @ViewBuilder
    private var leadingMark: some View {
        if let icon {
            Image(systemName: icon)
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundStyle(isHighlighted ? Theme.ink : Theme.sidebarMuted)
        } else if let tint {
            Circle()
                .fill(tint)
                .frame(width: 8.5, height: 8.5)
                .overlay {
                    Circle()
                        .stroke(Color.white.opacity(0.42), lineWidth: 0.8)
                }
                .shadow(color: tint.opacity(0.62), radius: 5, x: 0, y: 0)
        } else {
            Color.clear
        }
    }

    @ViewBuilder
    private var rowBackground: some View {
        if isDropTargeted {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.sidebarSelection)
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Theme.accentFill.opacity(0.26))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Theme.accentGlow.opacity(0.95), lineWidth: 1.7)
                }
                .shadow(color: Theme.accentGlow.opacity(0.36), radius: 12, x: 0, y: 4)
        } else if isSelected {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.sidebarSelection)
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Theme.sidebarSelectionStroke, lineWidth: 1)
                }
                .shadow(color: Color.black.opacity(0.10), radius: 7, x: 0, y: 3)
        } else if hovering {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.sidebarHover)
        } else {
            Color.clear
        }
    }
}
