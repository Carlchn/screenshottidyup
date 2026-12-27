import SwiftUI
import ShotShelfCore

struct SettingsView: View {
    let model: LibraryModel

    private var isDefaultFolder: Bool {
        model.state.settings.sourcePath == LibrarySettings.defaultSourcePath
    }

    var body: some View {
        ZStack {
            AmbientBackdrop()

            ScrollView(.vertical) {
                VStack(spacing: 14) {
                    SettingsSection(
                        title: "截图来源",
                        footer: "截图册只读取这个文件夹里的图片。更换或移除文件夹，都不会移动、重命名或改动原文件。"
                    ) {
                        Text(model.effectiveSourceURL.path)
                            .font(.system(size: 12.5))
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                            .truncationMode(.middle)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        HStack(spacing: 8) {
                            Button("更换文件夹…") {
                                model.chooseSourceFolder()
                            }
                            .glassButton(prominent: true)

                            Button("在访达中显示") {
                                model.revealSourceFolder()
                            }
                            .glassButton()

                            Button("恢复桌面") {
                                model.restoreDefaultSourceFolder()
                            }
                            .glassButton()
                            .disabled(isDefaultFolder)
                            .help(isDefaultFolder ? "当前已经是默认的桌面文件夹" : "改回 ~/Desktop")
                        }
                    }

                    SettingsSection(title: "自动发现") {
                        Toggle(
                            "把文件夹里的所有图片都当作截图",
                            isOn: Binding(
                                get: { model.state.settings.includeAllImages },
                                set: { model.setIncludeAllImages($0) }
                            )
                        )
                        .toggleStyle(.switch)
                        .tint(Theme.accentFill)
                        .font(UIFonts.bodyMedium)
                        .foregroundStyle(Theme.ink)

                        Text("关闭时只列出文件名像截图的图片（例如「截屏…」「Screenshot…」「CleanShot…」）。改名后的截图可以打开这一项。")
                            .font(UIFonts.small)
                            .foregroundStyle(Theme.inkSecondary)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    SettingsSection(title: "数据与隐私") {
                        Text(model.dataFolderPath)
                            .font(.system(size: 12.5))
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                            .truncationMode(.middle)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Button("在访达中显示资料库") {
                            model.revealDataFolder()
                        }
                        .glassButton()

                        Text("资料库里只有相册归属、手动归类和画面文字索引，不保存原图副本，也不会离开这台 Mac。删除相册只会删掉整理记录，不会删除截图。")
                            .font(UIFonts.small)
                            .foregroundStyle(Theme.inkSecondary)
                            .lineSpacing(2.5)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 2)
                    }
                }
                .padding(20)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .frame(width: 600, height: 560)
    }
}

private struct SettingsSection<Content: View>: View {
    let title: String
    var footer: String? = nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(UIFonts.bodyMedium)
                .foregroundStyle(Theme.inkSecondary)
                .padding(.leading, 5)

            VStack(alignment: .leading, spacing: 12) {
                content()

                if let footer {
                    Rectangle()
                        .fill(Theme.hairline)
                        .frame(height: 1)
                    Text(footer)
                        .font(UIFonts.small)
                        .foregroundStyle(Theme.inkSecondary)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassPanel(RoundedRectangle(cornerRadius: 23, style: .continuous))
        }
    }
}
