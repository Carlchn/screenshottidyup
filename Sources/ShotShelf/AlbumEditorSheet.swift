import SwiftUI
import ShotShelfCore

struct AlbumEditorSheet: View {
    let model: LibraryModel
    let prompt: AlbumPrompt

    @State private var name: String
    @State private var errorMessage: String?
    @FocusState private var nameFocused: Bool

    init(model: LibraryModel, prompt: AlbumPrompt) {
        self.model = model
        self.prompt = prompt
        _name = State(initialValue: prompt.initialName)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isCreate: Bool {
        if case .create = prompt.mode { return true }
        return false
    }

    private var title: String {
        isCreate ? "新建相册" : "重命名相册"
    }

    private var subtitle: String {
        isCreate
            ? "新相册是空的；创建后把截图拖进来。"
            : "只改相册名称，不改截图文件名，也不改它所在的位置。"
    }

    private var submitDisabled: Bool {
        trimmedName.isEmpty || trimmedName.count > 24
    }

    var body: some View {
        ZStack {
            AmbientBackdrop()

            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: 13) {
                    ScopeGlyph(
                        symbolName: "rectangle.stack.badge.plus",
                        tint: Theme.accentText,
                        size: 46
                    )

                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(UIFonts.inspectorTitle)
                            .foregroundStyle(Theme.ink)
                        Text(subtitle)
                            .font(UIFonts.body)
                            .foregroundStyle(Theme.inkSecondary)
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.bottom, 22)

                ZStack(alignment: .leading) {
                    if name.isEmpty {
                        Text("例如：项目 A 参考")
                            .font(.system(size: 14.5, weight: .regular))
                            .foregroundStyle(Theme.inkSecondary)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }

                    TextField("", text: $name)
                        .textFieldStyle(.plain)
                        .font(.system(size: 14.5, weight: .regular))
                        .foregroundStyle(Theme.ink)
                        .focused($nameFocused)
                        .onSubmit {
                            submit()
                        }
                        .accessibilityLabel("相册名称")
                }
                .padding(.horizontal, 15)
                .frame(height: 44)
                .background {
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .fill(Theme.insetFillStrong)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .stroke(
                            errorMessage != nil
                                ? Theme.danger
                                : (nameFocused ? Theme.accentGlow.opacity(0.95) : Theme.hairlineStrong),
                            lineWidth: (errorMessage != nil || nameFocused) ? 1.6 : 1
                        )
                }
                .accessibilityValue(name)

                HStack(alignment: .top, spacing: 10) {
                    if let errorMessage {
                        Label(errorMessage, systemImage: "exclamationmark.circle.fill")
                            .font(UIFonts.small)
                            .foregroundStyle(Theme.danger)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityLabel("错误：\(errorMessage)")
                    }

                    Spacer(minLength: 6)

                    Text("\(name.count)/24")
                        .font(UIFonts.small.monospacedDigit())
                        .foregroundStyle(name.count > 24 ? Theme.danger : Theme.inkTertiary)
                        .fixedSize()
                        .accessibilityLabel("已输入 \(name.count) 个字，最多 24 个字")
                }
                .frame(minHeight: 18)
                .padding(.top, 9)
                .padding(.bottom, 20)

                HStack(spacing: 9) {
                    Spacer(minLength: 0)

                    Button("取消") {
                        model.cancelAlbumPrompt()
                    }
                    .glassButton()
                    .keyboardShortcut(.cancelAction)

                    Button(isCreate ? "新建相册" : "保存名称") {
                        submit()
                    }
                    .glassButton(prominent: true)
                    .keyboardShortcut(.defaultAction)
                    .disabled(submitDisabled)
                }
            }
            .padding(26)
        }
        .frame(width: 460)
        .task {
            try? await Task.sleep(nanoseconds: 90_000_000)
            nameFocused = true
        }
        .onChange(of: name) { _, _ in
            if errorMessage != nil {
                errorMessage = nil
            }
        }
    }

    private func submit() {
        guard !submitDisabled else { return }
        if let message = model.submitAlbumPrompt(name: name) {
            withAnimation(.easeOut(duration: 0.16)) {
                errorMessage = message
            }
            nameFocused = true
        }
    }
}
