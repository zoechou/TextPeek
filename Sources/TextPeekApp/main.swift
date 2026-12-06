import AppKit

/// UI strings: English by default, Traditional Chinese when the user's preferred language is Chinese.
enum L {
    static let isChinese = Locale.preferredLanguages.first?.hasPrefix("zh") ?? false

    static let body = isChinese ? """
        TextPeek 已安裝。

        在 Finder 選取 Markdown、YAML、TOML、JSON 或原始碼檔案，按空白鍵即可預覽。

        如果沒有效果：
        1. 系統設定 → 一般 → 登入項目與延伸功能 → Quick Look，確認 TextPeek 已勾選
        2. 在終端機執行：qlmanage -r && qlmanage -r cache
        """ : """
        TextPeek is installed.

        Select a Markdown, YAML, TOML, JSON or source file in Finder and press Space to preview it.

        If nothing happens:
        1. System Settings → General → Login Items & Extensions → Quick Look: make sure TextPeek is enabled
        2. Run in Terminal: qlmanage -r && qlmanage -r cache
        """
    static let openSettings = isChinese ? "打開延伸功能設定" : "Open Extensions Settings"
    static let close = isChinese ? "關閉" : "Close"
}

// Minimal host app. Its only job is to carry the Quick Look extension and tell the user how to enable it.
final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!

    func applicationDidFinishLaunching(_ notification: Notification) {
        let text = NSTextField(wrappingLabelWithString: L.body)
        text.font = .systemFont(ofSize: 13)

        let settings = NSButton(title: L.openSettings, target: self, action: #selector(openSettings))
        settings.bezelStyle = .rounded
        let quit = NSButton(title: L.close, target: NSApp, action: #selector(NSApplication.terminate(_:)))
        quit.bezelStyle = .rounded
        quit.keyEquivalent = "\r"

        let buttons = NSStackView(views: [settings, quit])
        let stack = NSStackView(views: [text, buttons])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 16
        stack.edgeInsets = NSEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 460, height: 240),
                          styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "TextPeek"
        window.contentView = stack
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc func openSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.ExtensionsPreferences") {
            NSWorkspace.shared.open(url)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
