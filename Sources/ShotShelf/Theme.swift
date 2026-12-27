import AppKit
import ShotShelfCore
import SwiftUI

extension NSColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        self.init(srgbRed: red, green: green, blue: blue, alpha: alpha)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }

    init(hexString: String) {
        let cleaned = hexString.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let value = UInt32(cleaned, radix: 16) ?? 0x5F768F
        self.init(hex: value)
    }

    static func adaptive(
        light: UInt32,
        dark: UInt32,
        lightAlpha: CGFloat = 1,
        darkAlpha: CGFloat = 1
    ) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            let match = appearance.bestMatch(from: [.darkAqua, .aqua])
            let isDark = match == .darkAqua
            return NSColor(
                hex: isDark ? dark : light,
                alpha: isDark ? darkAlpha : lightAlpha
            )
        })
    }

    static func adaptive(light: UInt32, dark: UInt32, alpha: CGFloat) -> Color {
        adaptive(light: light, dark: dark, lightAlpha: alpha, darkAlpha: alpha)
    }
}

/// Semantic tokens for the Silver Optical Desk: native glass instruments
/// floating over a neutral field, with screenshots kept on a clear stage.
enum Theme {
    // MARK: Type & structure on the open stage
    static let ink = Color.adaptive(light: 0x171B1B, dark: 0xF4F5F5)
    static let inkSecondary = Color.adaptive(light: 0x465150, dark: 0xB6BFBD)
    static let inkTertiary = Color.adaptive(light: 0x5A6664, dark: 0x909C99)

    static let hairline = Color.adaptive(light: 0x161A1A, dark: 0xFFFFFF, lightAlpha: 0.10, darkAlpha: 0.16)
    static let hairlineStrong = Color.adaptive(light: 0x161A1A, dark: 0xFFFFFF, lightAlpha: 0.20, darkAlpha: 0.28)

    // MARK: Inset material for elements sitting inside glass panes
    static let insetFill = Color.adaptive(light: 0x161A1A, dark: 0xFFFFFF, lightAlpha: 0.05, darkAlpha: 0.07)
    static let insetFillStrong = Color.adaptive(light: 0x161A1A, dark: 0xFFFFFF, lightAlpha: 0.085, darkAlpha: 0.115)
    static let selectionFill = Color.adaptive(light: 0xFFFFFF, dark: 0xFFFFFF, lightAlpha: 0.52, darkAlpha: 0.13)
    static let selectionStroke = Color.adaptive(light: 0xFFFFFF, dark: 0xFFFFFF, lightAlpha: 0.86, darkAlpha: 0.24)

    // MARK: Navigation glass pane selection
    static let sidebarHover = Color.adaptive(light: 0x161A1A, dark: 0xFFFFFF, lightAlpha: 0.05, darkAlpha: 0.07)
    static let sidebarSelection = Color.adaptive(light: 0xFFFFFF, dark: 0xFFFFFF, lightAlpha: 0.66, darkAlpha: 0.16)
    static let sidebarSelectionStroke = Color.adaptive(light: 0xFFFFFF, dark: 0xFFFFFF, lightAlpha: 0.95, darkAlpha: 0.26)
    static let sidebarText = Color.adaptive(light: 0x171B1B, dark: 0xF4F5F5)
    static let sidebarMuted = Color.adaptive(light: 0x465150, dark: 0xB6BFBD)
    static let sidebarFaint = Color.adaptive(light: 0x5A6664, dark: 0x909C99)

    // MARK: Accent — one restrained eucalyptus teal
    static let accent = Color.adaptive(light: 0x1E766C, dark: 0x8FE3D8)
    static let accentText = Color.adaptive(light: 0x186A61, dark: 0x8FE3D8)
    static let accentFill = Color(hex: 0x1E766C)
    static let accentFillHover = Color(hex: 0x186A61)
    static let accentSoft = Color.adaptive(light: 0xD9ECE8, dark: 0x1C3733, lightAlpha: 0.78, darkAlpha: 0.78)
    static let accentGlow = Color(hex: 0x72BEB3)
    static let selectionRing = Color.adaptive(light: 0x1E766C, dark: 0x8FE3D8)
    static let focusRing = Color.adaptive(light: 0x1E766C, dark: 0x9DE6DD)
    static let onAccent = Color.white

    // MARK: Status
    static let warning = Color.adaptive(light: 0x805610, dark: 0xF3BD5F)
    static let warningSoft = Color.adaptive(light: 0xFAEBCB, dark: 0x3A2D16, lightAlpha: 0.86, darkAlpha: 0.86)
    static let danger = Color.adaptive(light: 0xA43D2D, dark: 0xFF8F7A)
    static let dangerSoft = Color.adaptive(light: 0xFCE1DB, dark: 0x44231F, lightAlpha: 0.86, darkAlpha: 0.86)

    // MARK: Surfaces for thumbnails, previews, fallbacks and insets
    static let slideBackdrop = Color.adaptive(light: 0xFFFFFF, dark: 0x2A2D2F, lightAlpha: 0.56, darkAlpha: 0.48)
    static let slideSheen = Color.adaptive(light: 0xFFFFFF, dark: 0xFFFFFF, lightAlpha: 0.42, darkAlpha: 0.08)
    static let previewBackdrop = Color.adaptive(light: 0x161A1A, dark: 0x050606, lightAlpha: 0.06, darkAlpha: 0.36)
    static let glassFallbackFill = Color.adaptive(light: 0xF4F5F5, dark: 0x222527, lightAlpha: 0.76, darkAlpha: 0.62)
    static let glassOpaqueFill = Color.adaptive(light: 0xF1F2F2, dark: 0x1B1E20)
    static let glassRim = Color.adaptive(light: 0xFFFFFF, dark: 0xFFFFFF, lightAlpha: 0.78, darkAlpha: 0.30)
    static let glassRimSoft = Color.adaptive(light: 0xFFFFFF, dark: 0xFFFFFF, lightAlpha: 0.32, darkAlpha: 0.12)
    static let panelShadow = Color.adaptive(light: 0x1A1C1C, dark: 0x000000, lightAlpha: 0.16, darkAlpha: 0.48)
    static let cardShadow = Color.adaptive(light: 0x1A1C1C, dark: 0x000000, lightAlpha: 0.22, darkAlpha: 0.56)
    static let hoverShadow = Color.adaptive(light: 0x1A1C1C, dark: 0x000000, lightAlpha: 0.28, darkAlpha: 0.66)

    // MARK: Neutral silver field — no hue in the backdrop
    static let stageTop = Color.adaptive(light: 0xF4F4F3, dark: 0x17191B)
    static let stageMiddle = Color.adaptive(light: 0xECEDEC, dark: 0x101214)
    static let stageBottom = Color.adaptive(light: 0xE4E5E5, dark: 0x090A0B)
    static let ambientLight = Color.adaptive(light: 0xFFFFFF, dark: 0xB8BEC4)
    static let ambientDark = Color.adaptive(light: 0xB9BCBE, dark: 0x000000)

    // MARK: Monochrome brand tile
    static let brandTop = Color.adaptive(light: 0xFAFAFA, dark: 0x3A3E40)
    static let brandBottom = Color.adaptive(light: 0xC9CDCF, dark: 0x191B1D)
    static let brandGlyph = Color.adaptive(light: 0x1A1E1F, dark: 0xF1F3F3)

    static func categoryTint(_ category: AlbumCategory) -> Color {
        Color(hexString: category.tintHex)
    }
}

enum Layout {
    static let windowMinWidth: CGFloat = 1120
    static let windowMinHeight: CGFloat = 720
    static let outerInset: CGFloat = 16
    static let paneGap: CGFloat = 14
    static let sidebarWidth: CGFloat = 236
    static let inspectorWidth: CGFloat = 312
    static let topBarHeight: CGFloat = 56
    /// Height reserved at the top of the window for the native titlebar and
    /// its traffic lights. The glass panes begin below this band, so the
    /// system controls never land on the sidebar's rounded corner.
    static let nativeTitlebarClearance: CGFloat = 42
    static let contentHorizontalPadding: CGFloat = 28
    static let panelRadius: CGFloat = 30
    static let tileRadius: CGFloat = 17
    static let controlRadius: CGFloat = 14
    static let gridMinimum: CGFloat = 158
    static let gridMaximum: CGFloat = 220
    static let gridSpacing: CGFloat = 18
}

enum UIFonts {
    static let pageTitle = Font.system(size: 30, weight: .bold)
    static let inspectorTitle = Font.system(size: 20, weight: .semibold)
    static let emptyTitle = Font.system(size: 22, weight: .semibold)
    static let brand = Font.system(size: 19, weight: .semibold)
    static let sectionLabel = Font.system(size: 11, weight: .semibold)
    static let body = Font.system(size: 13, weight: .regular)
    static let bodyMedium = Font.system(size: 13, weight: .medium)
    static let small = Font.system(size: 11.5, weight: .regular)
    static let smallMedium = Font.system(size: 11.5, weight: .medium)
    static let caption = Font.system(size: 12.5, weight: .medium)
    static let control = Font.system(size: 13, weight: .medium)
    static let count = Font.system(size: 12, weight: .medium).monospacedDigit()
}

struct PressScaleButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.95

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Opaque, toned pill used inside a glass pane and as the pre-macOS 26 fallback.
struct PrimaryActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(UIFonts.control)
            .foregroundStyle(Theme.onAccent)
            .padding(.horizontal, 16)
            .frame(height: 38)
            .background(
                Capsule(style: .continuous)
                    .fill(configuration.isPressed ? Theme.accentFillHover : Theme.accentFill)
                    .overlay {
                        Capsule(style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.50), Color.white.opacity(0.06)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.8
                            )
                    }
                    .opacity(isEnabled ? 1 : 0.42)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct SecondaryActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(UIFonts.control)
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 16)
            .frame(height: 38)
            .background(
                Capsule(style: .continuous)
                    .fill(configuration.isPressed ? Theme.selectionFill : Theme.insetFill)
                    .overlay {
                        Capsule(style: .continuous)
                            .stroke(Theme.hairlineStrong, lineWidth: 1)
                    }
                    .opacity(isEnabled ? 1 : 0.42)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Fallback for circular chrome controls on older systems or when transparency
/// is reduced. On macOS 26 the native glass button styles are used instead.
struct CircleActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    let isActive: Bool
    var size: CGFloat = 38

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isActive ? Theme.onAccent : Theme.ink)
            .frame(width: size, height: size)
            .background {
                Circle()
                    .fill(
                        isActive
                            ? (configuration.isPressed ? Theme.accentFillHover : Theme.accentFill)
                            : (configuration.isPressed ? Theme.insetFillStrong : Theme.insetFill)
                    )
                    .overlay {
                        Circle()
                            .stroke(
                                isActive ? Theme.accentGlow.opacity(0.90) : Theme.hairlineStrong,
                                lineWidth: 1
                            )
                    }
            }
            .shadow(
                color: isActive ? Theme.accentGlow.opacity(0.38) : Color.clear,
                radius: 8,
                x: 0,
                y: 3
            )
            .opacity(isEnabled ? 1 : 0.42)
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
