import AppKit

// メニューバー常駐アプリのエントリポイント。
// Dock アイコンを出さない常駐アプリにするため activationPolicy を .accessory にする。
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
