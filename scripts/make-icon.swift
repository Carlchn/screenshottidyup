import AppKit
import CoreGraphics
import Foundation
import SwiftUI

let outputPath = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : "AppIcon-1024.png"

func shade(_ hex: UInt32, _ alpha: Double = 1) -> Color {
    Color(
        .sRGB,
        red: Double((hex >> 16) & 0xFF) / 255,
        green: Double((hex >> 8) & 0xFF) / 255,
        blue: Double(hex & 0xFF) / 255,
        opacity: alpha
    )
}

let ink = shade(0x1A1E1F)
let teal = shade(0x1E766C)
let silverTop = shade(0xFAFAF9)
let silverBottom = shade(0xD3D6D7)

/// The screenshot contact-print mark in the app's neutral glass world:
/// a silver squircle holding two overlapping frosted panes and one teal pin.
struct AppIconView: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 188, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [silverTop, silverBottom],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 188, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.72), Color.clear, Color.white.opacity(0.14)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 188, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.94), shade(0xB5B9BB, 0.86)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 4
                        )
                }
                .frame(width: 824, height: 824)
                .shadow(color: Color.black.opacity(0.24), radius: 34, x: 0, y: 24)

            // Back pane: a second screenshot print, slightly rotated.
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.78), shade(0xD6D9DA, 0.66)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(shade(0x7B8387, 0.35))
                    .frame(width: 176, height: 12)
                    .offset(x: 34, y: 36)
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(shade(0x7B8387, 0.24))
                    .frame(width: 112, height: 10)
                    .offset(x: 34, y: 60)
            }
            .frame(width: 404, height: 292)
            .overlay {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.78), lineWidth: 4)
            }
            .rotationEffect(.degrees(-7))
            .offset(x: 56, y: 28)
            .shadow(color: Color.black.opacity(0.18), radius: 28, x: 0, y: 22)

            // Front pane: the primary screenshot print.
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 40, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white, shade(0xF0F1F1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                VStack(alignment: .leading, spacing: 22) {
                    HStack(spacing: 12) {
                        Circle()
                            .fill(ink.opacity(0.88))
                            .frame(width: 16, height: 16)
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(ink.opacity(0.86))
                            .frame(width: 96, height: 14)
                        Spacer()
                        Circle()
                            .fill(teal)
                            .frame(width: 22, height: 22)
                    }

                    Rectangle()
                        .fill(shade(0x111515, 0.10))
                        .frame(height: 2)

                    HStack(alignment: .top, spacing: 20) {
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [shade(0xEBEDED), shade(0xD8DBDC)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color.white.opacity(0.94))
                                .frame(width: 152, height: 92)
                                .overlay(alignment: .topLeading) {
                                    VStack(alignment: .leading, spacing: 9) {
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .fill(ink.opacity(0.76))
                                            .frame(width: 64, height: 9)
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .fill(ink.opacity(0.24))
                                            .frame(width: 104, height: 7)
                                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                                            .fill(ink.opacity(0.16))
                                            .frame(width: 82, height: 7)
                                    }
                                    .padding(16)
                                }
                                .padding(16)
                            Circle()
                                .fill(ink.opacity(0.16))
                                .frame(width: 30, height: 30)
                                .offset(x: 166, y: 116)
                        }
                        .frame(width: 224, height: 162)

                        VStack(alignment: .leading, spacing: 13) {
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .fill(ink.opacity(0.90))
                                .frame(width: 122, height: 38)
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .fill(shade(0xD6D9DA, 0.86))
                                .frame(width: 122, height: 38)
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .fill(shade(0xC2C6C8, 0.86))
                                .frame(width: 122, height: 38)
                        }
                    }

                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(shade(0x1A1E1F, 0.70))
                            .frame(width: 156, height: 12)
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .fill(shade(0x1A1E1F, 0.22))
                            .frame(width: 92, height: 10)
                    }
                }
                .padding(30)
            }
            .frame(width: 436, height: 322)
            .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 40, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white, Color.white.opacity(0.55)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 5
                    )
            }
            .overlay {
                RoundedRectangle(cornerRadius: 40, style: .continuous)
                    .stroke(shade(0x969C9F, 0.34), lineWidth: 1.5)
            }
            .rotationEffect(.degrees(1.6))
            .offset(x: 64, y: -20)
            .shadow(color: Color.black.opacity(0.25), radius: 28, x: 0, y: 22)
        }
        .frame(width: 1024, height: 1024)
    }
}

let rendered: CGImage? = await MainActor.run {
    let renderer = ImageRenderer(content: AppIconView())
    renderer.scale = 1
    return renderer.cgImage
}

guard let rendered else {
    fputs("Unable to render icon\n", stderr)
    exit(1)
}
let representation = NSBitmapImageRep(cgImage: rendered)
guard let data = representation.representation(using: .png, properties: [:]) else {
    fputs("Unable to encode icon\n", stderr)
    exit(1)
}
let outputURL = URL(fileURLWithPath: outputPath)
try FileManager.default.createDirectory(
    at: outputURL.deletingLastPathComponent(),
    withIntermediateDirectories: true
)
try data.write(to: outputURL, options: .atomic)
print("Wrote \(outputURL.path)")
