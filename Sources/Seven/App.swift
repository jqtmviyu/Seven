import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate {
    internal var item: NSStatusItem!
    internal var panel: TranslationPanel?
    internal var selectionMenuItem: NSMenuItem!
    internal private(set) var settingsWindowController: SettingsWindowController!
    internal private(set) var historyWindowController: HistoryWindowController!
    internal var localKeyMonitor: Any?
    internal var selectionTask: Task<Void, Never>?
    internal var selectionGate = OperationGate()
    /// Whether the panel has a saved position; if so, reopen there instead of following the mouse.
    internal var hasRememberedPanelPosition = false
    internal static let panelFrameName = "SevenTranslationPanelV2"
    internal var preferredPanelHeight: CGFloat = 440
    internal let logger: DiagnosticLogging = FileDiagnosticLogger.shared
    private let historyStore = HistoryStore()
    private let dictionaryManager = ECDictionaryManager()
    internal private(set) lazy var model = TranslationModel(logger: logger, history: historyStore)
    // Clearing with ⌫ must persist across launches, so every translation shortcut opts into the unset state.
    internal let hotKeyManager = HotKeyManager(defaultShortcut: .selectionDefault, allowsUnset: true)
    internal let inputHotKeyManager = HotKeyManager(
        storageKey: "inputHotKey.v1",
        defaultShortcut: .inputDefault,
        identifierID: 3,
        actionLabel: "输入翻译",
        allowsUnset: true
    )
    internal let replacementHotKeyManager = HotKeyManager(
        storageKey: "replacementHotKey.v1", defaultShortcut: .replacementDefault,
        identifierID: 4, actionLabel: "翻译并替换", allowsUnset: true
    )
    internal private(set) lazy var inputReplacement: InputReplacementCoordinator = {
        #if DEBUG || SEVEN_DEVELOPMENT
        let trace: (@Sendable (String) -> Void)? = { InputReplacementTarget.trace($0) }
        #else
        let trace: (@Sendable (String) -> Void)? = nil
        #endif
        return InputReplacementCoordinator(trace: trace) { [weak self] in
            TranslationModel(logger: self?.logger ?? FileDiagnosticLogger.shared)
        }
    }()
    internal var replacementMenuItem: NSMenuItem!
    internal var inputMenuItem: NSMenuItem!
    internal let selectionReader = SelectionReader()
    private let launchAtLogin = LaunchAtLoginController()
    private let onboarding: OnboardingFlow?
    internal private(set) var onboardingWindowController: OnboardingWindowController?

    init(onboarding: OnboardingFlow? = nil) {
        self.onboarding = onboarding
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        ThemeManager.shared.start(observing: NSApp)
        setupMenu()
        setupStatusItem()
        setupAuxiliaryWindows()
        connectModelActions()
        setupHotKeys()
        NotificationCenter.default.addObserver(
            self, selector: #selector(interfaceLanguageDidChange(_:)),
            name: InterfaceLanguageState.didChange, object: InterfaceLanguageState.shared
        )
        Task { await logger.record(.info, "app_launched", metadata: [
            "version": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "development"
        ]) }
        let shouldShowOnboarding = onboarding?.shouldShow() == true
        if shouldShowOnboarding { showOnboarding() }
    }
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        cancelSelectionWork()
        inputReplacement.terminate()
        return .terminateNow
    }

    func applicationWillTerminate(_ notification: Notification) {
        model.cancel()
        cancelSelectionWork()
        hotKeyManager.stop()
        inputHotKeyManager.stop()
        replacementHotKeyManager.stop()
        inputReplacement.terminate()
        if let localKeyMonitor { NSEvent.removeMonitor(localKeyMonitor) }
        localKeyMonitor = nil
    }

    private func setupAuxiliaryWindows() {
        settingsWindowController = SettingsWindowController(
            model: model,
            inputHotKeyManager: inputHotKeyManager,
            replacementHotKeyManager: replacementHotKeyManager,
            hotKeyManager: hotKeyManager,
            launchAtLogin: launchAtLogin,
            history: historyStore,
            dictionaryManager: dictionaryManager,
            diagnostics: logger
        )
        historyWindowController = HistoryWindowController(store: historyStore, speech: model.speech)
    }

    private func showOnboarding() {
        guard let onboarding else { return }
        let controller = OnboardingWindowController(
            flow: onboarding,
            launchAtLogin: launchAtLogin,
            openInput: { [weak self] in
                guard let self else { return }
                showPanel()
                (panel?.contentViewController as? AppKitTranslationViewController)?.focusInput()
            },
            didClose: { [weak self] in self?.onboardingWindowController = nil }
        )
        onboardingWindowController = controller
        controller.show()
    }

    private func connectModelActions() {
        model.onHide = { [weak self] in self?.panel?.dismiss() }
        model.onOpenSettings = { [weak self] in self?.showSettings() }
        model.onOpenHistory = { [weak self] in self?.showHistory() }
    }

}

@main
enum SevenApp {
    @MainActor static func main() {
        let defaults = UserDefaults.standard
        let bundleIdentifier = Bundle.main.bundleIdentifier
        PreferencesDomainMigration.migrateIfNeeded(bundleIdentifier: bundleIdentifier, defaults: defaults)
        if CommandLine.arguments.contains("--check-credential-access") {
            do {
                let store = CredentialStoreFactory.make()
                let instances = SettingsStore().serviceInstances ?? []
                let present = try instances.filter { !$0.provider.isBuiltIn }.contains { try !store.read(account: $0.configuration.credentialAccount).isEmpty }
                print("credential_present=\(present)")
            } catch {
                try? FileHandle.standardError.write(contentsOf: Data("credential_access_failed\n".utf8))
                Foundation.exit(EXIT_FAILURE)
            }
            return
        }
        // Shortcut setup saves default key bindings, so read pre-upgrade usage markers first.
        let onboarding = OnboardingFlow(defaults: defaults, hasExistingUsage: OnboardingFlow.hasExistingUsage(
            preferences: defaults.persistentDomain(forName: bundleIdentifier ?? "Seven") ?? [:],
            dataDirectory: AppDataPaths.directory(variant: AppDataPaths.variant(bundleIdentifier: bundleIdentifier))
        ))
        let app = NSApplication.shared
        let delegate = AppDelegate(onboarding: onboarding)
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
}
