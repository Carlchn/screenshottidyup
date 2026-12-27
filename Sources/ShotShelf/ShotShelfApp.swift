import AppKit
import SwiftUI

@main
@MainActor
struct ShotShelfApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var model = LibraryModel()

    var body: some Scene {
        Window("截图册", id: "library") {
            RootView(model: model)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentMinSize)
        .defaultSize(width: 1360, height: 860)
        .defaultPosition(.center)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("新建相册…") {
                    model.beginCreatingAlbum()
                }
                .keyboardShortcut("n", modifiers: .command)
            }

            CommandMenu("整理") {
                Button("搜索截图") {
                    NotificationCenter.default.post(name: .focusSearch, object: nil)
                }
                .keyboardShortcut("f", modifiers: .command)

                Button("重新扫描") {
                    model.rescan(userInitiated: true)
                }
                .keyboardShortcut("r", modifiers: .command)

                Divider()

                Button("选择截图文件夹…") {
                    model.chooseSourceFolder()
                }
                .keyboardShortcut("o", modifiers: [.command, .shift])

                Button("在访达中显示所选截图") {
                    model.revealSelectionInFinder()
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])
                .disabled(model.selectedIDs.isEmpty)
            }
        }

        Settings {
            SettingsView(model: model)
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        #if DEBUG
        let environment = ProcessInfo.processInfo.environment
        if environment["SHOTSHELF_APPEARANCE"] == "dark" {
            NSApp.appearance = NSAppearance(named: .darkAqua)
        }
        if let size = environment["SHOTSHELF_QA_SIZE"] {
            let parts = size.lowercased().split(separator: "x").compactMap { Double($0) }
            if parts.count == 2 {
                DispatchQueue.main.async {
                    NSApp.windows.first?.setContentSize(NSSize(width: parts[0], height: parts[1]))
                }
            }
        }
        #endif
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}
