import AppKit

/// Native flat grouping; rows are supplied by the composition root, preserving action and shortcut ownership.
@MainActor enum AppStatusMenu {
    /// Uses an app action instead of the system terminate: selector to prevent macOS from auto-attaching the quit icon.
    static func quitItem(target: NSObject?) -> NSMenuItem {
        let row = NSMenuItem(title: L10n.text("app.quit"), action: #selector(AppDelegate.quitSeven), keyEquivalent: "q")
        row.target = target; row.image = nil; row.keyEquivalentModifierMask = .command
        return row
    }
    static func build(translation: [NSMenuItem], settings: NSMenuItem, target: NSObject?) -> NSMenu {
        let menu = NSMenu()
        menu.addItem(.sectionHeader(title: L10n.text("translationGroup")))
        for row in translation { menu.addItem(row) }
        menu.addItem(.separator()); menu.addItem(settings)
        menu.addItem(.separator())
        menu.addItem(quitItem(target: target))
        return menu
    }
}
