import AppKit
import ShotShelfCore
import SwiftUI

/// A transparent strip behind the custom top chrome that lets the window drag.
struct WindowDragArea: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        DraggableBackgroundView()
    }

    func updateNSView(_ nsView: NSView, context: Context) {}

    private final class DraggableBackgroundView: NSView {
        override var mouseDownCanMoveWindow: Bool { true }

        override func mouseDown(with event: NSEvent) {
            window?.performDrag(with: event)
        }
    }
}

struct IconButton: View {
    let systemName: String
    let help: String
    var isActive: Bool = false
    var useGlass: Bool = true
    var size: CGFloat = 42
    var iconSize: CGFloat = 14
    var action: () -> Void

    @State private var hovering = false
    @FocusState private var focused: Bool
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        Group {
            if useGlass, #available(macOS 26.0, *), !reduceTransparency, !isActive {
                baseButton
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .controlSize(.large)
            } else {
                baseButton
                    .buttonStyle(CircleActionButtonStyle(isActive: isActive, size: size))
            }
        }
        .onHover { hovering = $0 }
        .help(help)
        .accessibilityLabel(help)
        .accessibilityAddTraits(isActive ? [.isSelected] : [])
    }

    private var baseButton: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(isActive ? Theme.onAccent : Theme.ink)
                .frame(width: size, height: size)
                .contentShape(Circle())
        }
        .focused($focused)
        .overlay {
            if focused {
                Circle()
                    .stroke(Theme.focusRing, lineWidth: 2)
                    .padding(-2.5)
            }
        }
    }
}

struct ShotThumbnailView: View {
    let shot: Shot
    /// 512 px covers the largest grid tile at 2x and is still sharp in the
    /// inspector preview. Both surfaces share this one cache entry, so
    /// selecting a screenshot never decodes a second copy of the same image.
    var maxPixel: CGFloat = 512

    private enum LoadState {
        case loading
        case loaded(NSImage)
        case failed
    }

    @State private var loadState: LoadState

    init(shot: Shot, maxPixel: CGFloat = 512) {
        self.shot = shot
        self.maxPixel = maxPixel
        if let cached = ThumbnailStore.shared.cached(for: shot, maxPixel: maxPixel) {
            _loadState = State(initialValue: .loaded(cached))
        } else {
            _loadState = State(initialValue: .loading)
        }
    }

    var body: some View {
        ZStack {
            switch loadState {
            case .loading:
                Image(systemName: "photo")
                    .font(.system(size: 20, weight: .light))
                    .foregroundStyle(Theme.inkTertiary.opacity(0.55))
            case .loaded(let image):
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .transition(.opacity)
            case .failed:
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(Theme.inkTertiary.opacity(0.75))
                    .accessibilityLabel("无法预览这张图片")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task(id: shot.thumbnailCacheKey) {
            if let cached = ThumbnailStore.shared.cached(for: shot, maxPixel: maxPixel) {
                loadState = .loaded(cached)
                return
            }
            loadState = .loading
            if let image = await ThumbnailStore.shared.thumbnail(for: shot, maxPixel: maxPixel) {
                guard !Task.isCancelled else { return }
                loadState = .loaded(image)
            } else if !Task.isCancelled {
                loadState = .failed
            }
        }
    }
}

/// A monochrome glass squircle with two overlapping panes and one restrained
/// teal pin. No hue enters the mark itself.
struct BrandMark: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Theme.brandTop, Theme.brandBottom],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.64), Color.white.opacity(0.0)],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: 24
                    )
                )
                .blendMode(.screen)

            RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                .fill(Theme.brandGlyph.opacity(0.92))
                .frame(width: 18, height: 13)
                .rotationEffect(.degrees(-12))
                .offset(x: -2.5, y: -1)

            RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                .stroke(Theme.brandGlyph.opacity(0.86), lineWidth: 1.4)
                .frame(width: 17, height: 13)
                .rotationEffect(.degrees(13))
                .offset(x: 3, y: 2)

            Circle()
                .fill(Theme.accentFill)
                .frame(width: 4.5, height: 4.5)
                .offset(x: 10, y: -10)
        }
        .frame(width: 38, height: 38)
        .overlay {
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Theme.glassRim, Theme.glassRimSoft],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: Theme.cardShadow, radius: 10, x: 0, y: 5)
        .accessibilityHidden(true)
    }
}

struct DragPreviewView: View {
    let count: Int

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.accentText)
            Text(count > 1 ? "拖动 \(count) 张截图" : "拖动这张截图")
                .font(UIFonts.control)
                .foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
        .glassPanel(
            Capsule(style: .continuous),
            tint: Theme.accentFill.opacity(0.12),
            interactive: true
        )
    }
}

struct ToastView: View {
    let message: ToastMessage

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: message.symbolName)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.accentText)
            Text(message.text)
                .font(UIFonts.bodyMedium)
                .foregroundStyle(Theme.ink)
                .lineLimit(2)
        }
        .padding(.horizontal, 17)
        .frame(minHeight: 44)
        .glassPanel(
            RoundedRectangle(cornerRadius: 22, style: .continuous),
            tint: Theme.accentFill.opacity(0.16),
            interactive: false
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(message.text)
    }
}

struct ScopeGlyph: View {
    let symbolName: String
    let tint: Color
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.34, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Theme.insetFillStrong, Theme.insetFill],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Image(systemName: symbolName)
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(Theme.ink)
        }
        .frame(width: size, height: size)
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(tint)
                .frame(width: 8, height: 8)
                .overlay {
                    Circle()
                        .stroke(Theme.glassRim, lineWidth: 1)
                }
                .offset(x: 3, y: -3)
        }
        .overlay {
            RoundedRectangle(cornerRadius: size * 0.34, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Theme.glassRim, Theme.glassRimSoft],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
        .shadow(color: Theme.cardShadow, radius: 12, x: 0, y: 6)
        .accessibilityHidden(true)
    }
}

/// A quiet accent-coloured text action that follows our palette instead of the
/// system link blue, while keeping button semantics and a visible focus ring.
struct LinkTextButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    @State private var hovering = false
    @FocusState private var focused: Bool

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 10.5, weight: .semibold))
                }
                Text(title)
                    .font(UIFonts.small.weight(.medium))
                    .underline(hovering, color: Theme.accentText)
            }
            .foregroundStyle(Theme.accentText)
            .padding(.horizontal, 6)
            .frame(minHeight: 28)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScaleButtonStyle(pressedScale: 0.97))
        .focused($focused)
        .overlay {
            if focused {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Theme.focusRing, lineWidth: 2)
                    .padding(-1)
            }
        }
        .onHover { hovering = $0 }
        .accessibilityLabel(title)
    }
}

struct SidebarSectionLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .font(UIFonts.sectionLabel)
            .tracking(0.7)
            .foregroundStyle(Theme.inkTertiary)
            .padding(.horizontal, 12)
            .padding(.top, 18)
            .padding(.bottom, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

@MainActor
@ViewBuilder
func organizeMenuItems(model: LibraryModel, ids: Set<String>) -> some View {
    let selectedShots = model.shots.filter { ids.contains($0.id) }
    let currentCategories = Set(selectedShots.compactMap(\.effectiveCategory))
    let manuallyOverridden = selectedShots.contains { $0.overrideCategory != nil }
    let currentCustomID: UUID? = {
        if case .custom(let id) = model.scope { return id }
        return nil
    }()
    let removableAlbum = currentCustomID.flatMap { albumID in
        model.state.customAlbums.first(where: { $0.id == albumID })
    }
    let canRemoveFromCurrent = removableAlbum.map { album in
        ids.contains { model.state.contains(shotID: $0, in: album.id) }
    } ?? false

    Section("智能相册") {
        ForEach(AlbumCategory.smartOrder) { category in
            let isCurrent = currentCategories.count == 1 && currentCategories.contains(category) && selectedShots.count == ids.count
            Button {
                model.organize(ids: ids, to: .smart(category))
            } label: {
                Label(category.title, systemImage: isCurrent ? "checkmark" : category.symbolName)
            }
        }
    }

    if !model.state.customAlbums.isEmpty {
        Section("我的相册") {
            ForEach(model.state.customAlbums) { album in
                let everyMember = !ids.isEmpty && ids.allSatisfy { model.state.contains(shotID: $0, in: album.id) }
                Button {
                    model.organize(ids: ids, to: .custom(album.id))
                } label: {
                    Label(album.name, systemImage: everyMember ? "checkmark" : "plus")
                }
            }
        }
    }

    if manuallyOverridden || canRemoveFromCurrent {
        Divider()
        if manuallyOverridden {
            Button {
                model.restoreAutomatic(ids: ids)
            } label: {
                Label("恢复自动分类", systemImage: "arrow.uturn.backward")
            }
        }
        if canRemoveFromCurrent, let album = removableAlbum {
            Button(role: .destructive) {
                model.removeFromCustomAlbum(ids: ids, albumID: album.id)
            } label: {
                Label("从「\(album.name)」移除", systemImage: "rectangle.stack.badge.minus")
            }
        }
    }
}
