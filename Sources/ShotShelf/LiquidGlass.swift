import SwiftUI

@available(macOS 26.0, *)
private func resolvedGlass(tint: Color?, interactive: Bool) -> Glass {
    var glass = Glass.regular
    if let tint {
        glass = glass.tint(tint)
    }
    if interactive {
        glass = glass.interactive()
    }
    return glass
}

/// Groups nearby glass controls so macOS 26 can blend and morph them as one
/// optical system. On older systems this is a transparent layout passthrough.
@ViewBuilder
func glassContainer<Content: View>(
    spacing: CGFloat = 12,
    @ViewBuilder content: () -> Content
) -> some View {
    if #available(macOS 26.0, *) {
        GlassEffectContainer(spacing: spacing, content: content)
    } else {
        content()
    }
}

extension View {
    /// Native Liquid Glass on macOS 26+, an ultra-thin material fallback below,
    /// and an opaque surface when the user asks to reduce transparency.
    func glassPanel<S: InsettableShape>(
        _ shape: S,
        tint: Color? = nil,
        interactive: Bool = false
    ) -> some View {
        modifier(GlassPanelModifier(shape: shape, tint: tint, interactive: interactive))
    }

    /// `.glassProminent` for the one primary action and `.glass` for secondary
    /// actions. Uses the toned capsule styles for older systems.
    func glassButton(
        prominent: Bool = false,
        shape: ButtonBorderShape = .capsule
    ) -> some View {
        modifier(GlassButtonModifier(prominent: prominent, shape: shape))
    }
}

private struct GlassPanelModifier<S: InsettableShape>: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    let shape: S
    let tint: Color?
    let interactive: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *), !reduceTransparency {
            content
                .glassEffect(resolvedGlass(tint: tint, interactive: interactive), in: shape)
                .shadow(color: Theme.panelShadow, radius: 24, x: 0, y: 14)
        } else {
            content
                .background {
                    ZStack {
                        if reduceTransparency {
                            shape.fill(Theme.glassOpaqueFill)
                        } else {
                            shape.fill(.ultraThinMaterial)
                            shape.fill(Theme.glassFallbackFill)
                        }
                        shape.fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.22),
                                    Color.clear,
                                    Color.white.opacity(0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    }
                }
                .overlay {
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [Theme.glassRim, Theme.glassRimSoft, Theme.hairlineStrong],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
                    .allowsHitTesting(false)
                }
                .shadow(color: Theme.panelShadow, radius: 26, x: 0, y: 16)
        }
    }
}

private struct GlassButtonModifier: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    let prominent: Bool
    let shape: ButtonBorderShape

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *), !reduceTransparency {
            if prominent {
                content
                    .buttonStyle(.glassProminent)
                    .buttonBorderShape(shape)
                    .controlSize(.large)
                    .tint(Theme.accentFill)
            } else {
                content
                    .buttonStyle(.glass)
                    .buttonBorderShape(shape)
                    .controlSize(.large)
            }
        } else if prominent {
            content.buttonStyle(PrimaryActionButtonStyle())
        } else {
            content.buttonStyle(SecondaryActionButtonStyle())
        }
    }
}

/// A full-window silver field. Only neutral light and shade enter the
/// backdrop, so the glass reads through translucency and refraction rather
/// than through colour.
struct AmbientBackdrop: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        GeometryReader { proxy in
            let width = max(proxy.size.width, 1)
            let height = max(proxy.size.height, 1)
            let isDark = colorScheme == .dark
            let energy = reduceTransparency ? 0.45 : 1.0
            let blurUnit = min(width, height)

            ZStack {
                LinearGradient(
                    colors: [Theme.stageTop, Theme.stageMiddle, Theme.stageBottom],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Ellipse()
                    .fill(Theme.ambientLight.opacity((isDark ? 0.20 : 0.82) * energy))
                    .frame(width: width * 0.62, height: height * 0.64)
                    .blur(radius: blurUnit * 0.14)
                    .offset(x: -width * 0.27, y: -height * 0.28)

                Ellipse()
                    .fill(Theme.ambientDark.opacity((isDark ? 0.50 : 0.30) * energy))
                    .frame(width: width * 0.54, height: height * 0.68)
                    .blur(radius: blurUnit * 0.16)
                    .offset(x: width * 0.30, y: height * 0.27)

                Ellipse()
                    .fill(Theme.ambientLight.opacity((isDark ? 0.08 : 0.38) * energy))
                    .frame(width: width * 0.30, height: height * 0.38)
                    .blur(radius: blurUnit * 0.115)
                    .offset(x: width * 0.26, y: -height * 0.34)

                RadialGradient(
                    colors: [Theme.stageMiddle.opacity(isDark ? 0.22 : 0.44), Color.clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: max(width, height) * 0.58
                )

                if isDark {
                    RadialGradient(
                        colors: [Color.clear, Color.black.opacity(0.26)],
                        center: .center,
                        startRadius: min(width, height) * 0.36,
                        endRadius: max(width, height) * 0.78
                    )
                }
            }
            .frame(width: width, height: height)
            .clipped()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
