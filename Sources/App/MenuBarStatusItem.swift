import AppKit

/// Owns the menu-bar status item button and its title text.
@MainActor
final class MenuBarStatusItem {
    private var statusItem: NSStatusItem?

    var button: NSStatusBarButton? {
        statusItem?.button
    }

    func setup(target: AnyObject, action: Selector) {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem = item
        guard let statusButton = item.button else {
            return
        }
        statusButton.image = NSImage(systemSymbolName: "chart.bar.fill", accessibilityDescription: "Claude Usage")
        statusButton.imagePosition = .imageLeading
        statusButton.target = target
        statusButton.action = action
    }

    func updateTitle(_ title: String) {
        statusItem?.button?.title = title
    }
}
