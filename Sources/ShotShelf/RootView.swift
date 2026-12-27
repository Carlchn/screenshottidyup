import AppKit
import SwiftUI
import ShotShelfCore

extension Notification.Name {
    static let focusSearch = Notification.Name("com.carl.shotshelf.focusSearch")
    static let qaOpenSettings = Notification.Name("com.carl.shotshelf.qaOpenSettings")
}

struct RootView: View {
    @Bindable var model: LibraryModel
    @Environment(\.openSettings) private var openSettings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            AmbientBackdrop()

            // The native titlebar keeps its own traffic lights. This full-width
            // strip keeps the same band draggable around them.
            WindowDragArea()
                .frame(maxWidth: .infinity)
                .frame(height: Layout.nativeTitlebarClearance)
                .frame(maxHeight: .infinity, alignment: .top)

            glassContainer(spacing: 16) {
                HStack(spacing: Layout.paneGap) {
                    SidebarView(model: model)
                        .frame(width: Layout.sidebarWidth)
                        .glassPanel(RoundedRectangle(cornerRadius: Layout.panelRadius, style: .continuous))

                    VStack(spacing: 10) {
                        TopBarView(model: model, openSettings: { openSettings() })
                            .frame(height: Layout.topBarHeight)

                        HStack(spacing: Layout.paneGap) {
                            LibraryContentView(model: model)

                            if model.inspectorPresented {
                                InspectorView(model: model)
                                    .frame(width: Layout.inspectorWidth)
                                    .glassPanel(
                                        RoundedRectangle(cornerRadius: Layout.panelRadius, style: .continuous)
                                    )
                                    .transition(
                                        .asymmetric(
                                            insertion: .opacity
                                                .combined(with: .scale(scale: 0.96, anchor: .trailing))
                                                .combined(with: .offset(x: 18)),
                                            removal: .opacity
                                                .combined(with: .scale(scale: 0.97, anchor: .trailing))
                                        )
                                    )
                            }
                        }
                        .frame(maxHeight: .infinity)
                    }
                }
                .padding(.horizontal, Layout.outerInset)
                .padding(.top, Layout.nativeTitlebarClearance)
                .padding(.bottom, Layout.outerInset)
            }
        }
        .ignoresSafeArea()
        .frame(minWidth: Layout.windowMinWidth, minHeight: Layout.windowMinHeight)
        .overlay(alignment: .bottom) {
            if let toast = model.toast {
                ToastView(message: toast)
                    .padding(.bottom, 28)
                    .transition(.move(edge: .bottom).combined(with: .opacity).combined(with: .scale(scale: 0.94)))
                    .allowsHitTesting(false)
                    .zIndex(20)
            }
        }
        .animation(reduceMotion ? nil : .snappy(duration: 0.28), value: model.toast?.id)
        .animation(reduceMotion ? nil : .smooth(duration: 0.32), value: model.inspectorPresented)
        .sheet(item: $model.albumPrompt) { prompt in
            AlbumEditorSheet(model: model, prompt: prompt)
        }
        .alert(
            "整理结果未能保存",
            isPresented: Binding(
                get: { model.storageError != nil },
                set: { if !$0 { model.dismissStorageError() } }
            )
        ) {
            Button("好") {
                model.dismissStorageError()
            }
        } message: {
            Text(model.storageError ?? "")
        }
        .task {
            model.start()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            model.handleAppActivation()
        }
        .onExitCommand {
            if !model.selectedIDs.isEmpty {
                model.clearSelection()
            } else if !model.query.isEmpty {
                model.query = ""
            }
        }
        .onChange(of: model.query) { _, _ in
            model.pruneSelection(closeWhenEmpty: false)
        }
        #if DEBUG
        .onReceive(NotificationCenter.default.publisher(for: .qaOpenSettings)) { _ in
            openSettings()
        }
        #endif
    }
}

private struct TopBarView: View {
    @Bindable var model: LibraryModel
    let openSettings: () -> Void

    var body: some View {
        ZStack {
            WindowDragArea()

            glassContainer(spacing: 10) {
                HStack(spacing: 10) {
                    SearchField(model: model)
                        .frame(width: 320)

                    Spacer(minLength: 12)

                    if model.isScanning || model.inFlightCount > 0 {
                        activityStatus
                            .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    }

                    SortMenu(model: model)

                    IconButton(
                        systemName: "sidebar.right",
                        help: model.inspectorPresented ? "隐藏检查器" : "显示检查器",
                        isActive: model.inspectorPresented
                    ) {
                        model.inspectorPresented.toggle()
                    }

                    IconButton(
                        systemName: "gearshape",
                        help: "设置"
                    ) {
                        openSettings()
                    }
                }
            }
            .padding(.horizontal, 2)
        }
        .frame(height: Layout.topBarHeight)
    }

    private var activityStatus: some View {
        HStack(spacing: 7) {
            ProgressView()
                .controlSize(.small)
                .scaleEffect(0.68)
                .frame(width: 14, height: 14)
                .tint(Theme.accentText)
                .accessibilityHidden(true)
            Text(model.isScanning ? "正在查看文件夹…" : "正在识别 \(model.inFlightCount) 张")
                .font(UIFonts.small)
                .foregroundStyle(Theme.inkSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .frame(height: 42)
        .glassPanel(Capsule(style: .continuous), interactive: false)
        .fixedSize()
        .accessibilityElement(children: .combine)
    }
}

private struct SearchField: View {
    @Bindable var model: LibraryModel
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundStyle(focused ? Theme.accentText : Theme.inkSecondary)
                .accessibilityHidden(true)

            ZStack(alignment: .leading) {
                if model.query.isEmpty {
                    Text("搜索文件名或画面文字")
                        .font(UIFonts.body)
                        .foregroundStyle(Theme.inkSecondary)
                        .lineLimit(1)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }

                TextField("", text: $model.query)
                    .textFieldStyle(.plain)
                    .font(UIFonts.body)
                    .foregroundStyle(Theme.ink)
                    .focused($focused)
                    .accessibilityLabel("搜索当前相册的文件名或识别文字")
            }

            if !model.query.isEmpty {
                Button {
                    model.query = ""
                    focused = true
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Theme.inkSecondary)
                        .frame(width: 26, height: 26)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressScaleButtonStyle())
                .help("清除搜索")
                .accessibilityLabel("清除搜索")
            }
        }
        .padding(.horizontal, 15)
        .frame(height: 44)
        .glassPanel(
            Capsule(style: .continuous),
            tint: focused ? Theme.accentFill.opacity(0.10) : nil,
            interactive: true
        )
        .overlay {
            if focused {
                Capsule(style: .continuous)
                    .stroke(Theme.accentGlow.opacity(0.92), lineWidth: 1.5)
                    .padding(1.2)
                    .allowsHitTesting(false)
            }
        }
        .contentShape(Capsule(style: .continuous))
        .onTapGesture {
            focused = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .focusSearch)) { _ in
            focused = true
        }
        .onExitCommand {
            if !model.query.isEmpty {
                model.query = ""
            } else {
                focused = false
            }
        }
    }
}

private struct SortMenu: View {
    let model: LibraryModel
    @State private var presenting = false

    private var shortTitle: String {
        switch model.state.settings.sortOrder {
        case .newest: "最新优先"
        case .oldest: "最早优先"
        case .name: "文件名"
        }
    }

    var body: some View {
        Button {
            presenting.toggle()
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "arrow.up.arrow.down")
                    .font(.system(size: 12, weight: .semibold))
                Text(shortTitle)
                    .font(UIFonts.control)
                Image(systemName: "chevron.down")
                    .font(.system(size: 8.5, weight: .bold))
                    .foregroundStyle(Theme.inkSecondary)
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 15)
            .frame(height: 40)
            .contentShape(Capsule(style: .continuous))
        }
        .glassButton(shape: .capsule)
        .help("更改排序方式")
        .accessibilityLabel("排序方式，\(shortTitle)")
        .popover(isPresented: $presenting, arrowEdge: .bottom) {
            VStack(spacing: 2) {
                ForEach(ShotSortOrder.allCases) { order in
                    SortOptionRow(
                        order: order,
                        isSelected: model.state.settings.sortOrder == order
                    ) {
                        model.setSortOrder(order)
                        presenting = false
                    }
                }
            }
            .padding(10)
            .frame(width: 220)
            .background(Theme.glassOpaqueFill.opacity(0.94))
        }
    }
}

private struct SortOptionRow: View {
    let order: ShotSortOrder
    let isSelected: Bool
    let action: () -> Void

    @State private var hovering = false
    @FocusState private var focused: Bool

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: order.symbolName)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(Theme.inkSecondary)
                    .frame(width: 18)
                Text(order.title)
                    .font(UIFonts.body)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: 8)
                if isSelected {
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
        .accessibilityLabel(isSelected ? "\(order.title)，当前排序" : order.title)
    }
}
