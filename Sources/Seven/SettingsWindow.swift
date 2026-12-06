import AppKit
import Combine
import SwiftUI

@MainActor
final class SettingsWindowController: NSWindowController, NSWindowDelegate {
    private var makeWindow: (() -> NSWindow)?
    private let sectionRequests = CurrentValueSubject<SettingsSection?, Never>(nil)
    private let launchAtLogin: LaunchAtLoginController

    init(
        model: TranslationModel,
        inputHotKeyManager: HotKeyManager,
        replacementHotKeyManager: HotKeyManager,
        hotKeyManager: HotKeyManager,
        launchAtLogin: LaunchAtLoginController,
        history: HistoryStore,
        dictionaryManager: ECDictionaryManager,
        diagnostics: DiagnosticLogging
    ) {
        self.launchAtLogin = launchAtLogin
        makeWindow = { [sectionRequests] in
            let window = SettingsCloseConfirmingWindow(
                contentRect: NSRect(x: 0, y: 0, width: Design.Settings.windowWidth, height: 680),
                styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                backing: .buffered,
                defer: false
            )
            window.title = L10n.text("sevenSettings")
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            window.toolbarStyle = .unified
            window.isReleasedWhenClosed = false
            window.contentMinSize = NSSize(width: Design.Settings.windowWidth, height: Design.Settings.minimumHeight)
            window.contentMaxSize = NSSize(width: Design.Settings.windowWidth, height: Design.Settings.maximumHeight)
            window.setFrameAutosaveName("SevenSettingsWindowV2")
            window.contentView = ChromeHostingView(content: SettingsView(
                model: model,
                replacementHotKeyManager: replacementHotKeyManager,
                inputHotKeyManager: inputHotKeyManager,
                hotKeyManager: hotKeyManager,
                launchAtLogin: launchAtLogin,
                history: history,
                dictionaryManager: dictionaryManager,
                diagnostics: diagnostics,
                sectionRequests: sectionRequests
            ))
            window.center()
            return window
        }
        super.init(window: nil)
    }

    // Declare on-demand loading identity; loadWindow constructs the window directly without loading a nib.
    override var windowNibName: NSNib.Name? { NSNib.Name("SettingsWindow") }

    override func loadWindow() {
        guard let makeWindow else { return }
        window = makeWindow()
        window?.delegate = self
        self.makeWindow = nil
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func windowWillClose(_ notification: Notification) {
        (notification.object as? SettingsCloseConfirmingWindow)?.onClose?()
    }

    override func showWindow(_ sender: Any?) {
        if window?.isVisible == false { launchAtLogin.refresh() }
        super.showWindow(sender)
    }

    func show(section: SettingsSection? = nil) {
        if let section { sectionRequests.send(section) }
        NSApp.activate(ignoringOtherApps: true)
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
    }
}
