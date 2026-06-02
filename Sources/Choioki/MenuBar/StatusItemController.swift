import AppKit
import SwiftUI

/// メニューバーの NSStatusItem と、クリックで開閉する NSPopover を管理する。
///
/// D&D を細かく制御するため MenuBarExtra ではなく AppKit で組む（CLAUDE.md 4節）。
@MainActor
final class StatusItemController: NSObject {
    private let statusItem: NSStatusItem
    private let popover: NSPopover
    private let viewModel = ShelfViewModel(manager: ShelfStoreFactory.makeDefault())

    override init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        popover = NSPopover()
        super.init()

        configurePopover()
        configureStatusButton()
    }

    private func configurePopover() {
        // Finder からドラッグして入れる動線を成立させるため、外側クリックでは閉じない。
        // （.transient だと Finder を掴んだ瞬間に閉じてしまう）。閉じるのはアイコン再クリック。
        popover.behavior = .applicationDefined
        popover.contentSize = NSSize(width: 300, height: 360)
        popover.contentViewController = NSHostingController(rootView: ShelfView(viewModel: viewModel))
    }

    private func configureStatusButton() {
        guard let button = statusItem.button else { return }
        button.image = NSImage(systemSymbolName: "tray.full", accessibilityDescription: "Choioki")
        button.image?.isTemplate = true // メニューバーの配色に同化させる
        button.action = #selector(togglePopover)
        button.target = self
    }

    @objc private func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}
