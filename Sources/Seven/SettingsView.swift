import SwiftUI
import AppKit
import Combine
import CoreGraphics
import Observation

/// One-shot feedback for the current settings pane, held separately from saved configuration and system state.
@MainActor @Observable
final class SettingsPageFeedback {
    enum ServiceOperation {
        case saved
        case failed(LocalizedMessage)

        var message: LocalizedMessage {
            switch self {
            case .saved: return .key("saved")
            case .failed(let message): return message
            }
        }

        var isError: Bool {
            if case .failed = self { return true }
            return false
        }
    }

    var serviceOperation: ServiceOperation?
    var keyIsRevealed = false

    func clear() {
        serviceOperation = nil
        keyIsRevealed = false
    }
}

enum SettingsSection: String, CaseIterable, Identifiable {
    case translation, service, speech, history, general, about
#if DEBUG || SEVEN_DEVELOPMENT
    case diagnostics
#endif

    var id: Self { self }
    var title: String {
        switch self {
        case .translation: return L10n.text("translationSettings")
        case .service: return L10n.text("translationServices")
        case .speech: return L10n.text("textToSpeech")
        case .history: return L10n.text("history.title")
        case .general: return L10n.text("generalSettings")
        case .about: return L10n.text("about")
#if DEBUG || SEVEN_DEVELOPMENT
        case .diagnostics: return L10n.text("diagnostics")
#endif
        }
    }
    private static let serviceIconTint = Color(red: 0.05, green: 0.54, blue: 0.73)

    var sidebarIcon: SettingsSidebarIcon {
        switch self {
        case .translation:
            return SettingsSidebarIcon(
                "character.book.closed.fill",
                tint: .blue,
                darkTint: Color(red: 0.12, green: 0.48, blue: 0.79),
                symbolSize: Design.Settings.sidebarLargeSymbolSize
            )
        case .service:
            return SettingsSidebarIcon("globe", tint: Self.serviceIconTint)
        case .speech:
            return SettingsSidebarIcon("speaker.wave.2.fill", tint: Color(red: 0.57, green: 0.25, blue: 0.81))
        case .history:
            return SettingsSidebarIcon("clock.fill", tint: .indigo, darkTint: Color(red: 0.36, green: 0.32, blue: 0.70))
        case .general: return SettingsSidebarIcon("gearshape.fill")
        case .about: return SettingsSidebarIcon("info.circle.fill")
#if DEBUG || SEVEN_DEVELOPMENT
        case .diagnostics: return SettingsSidebarIcon("stethoscope")
#endif
        }
    }

    var sidebarTitle: String {
        switch self {
        case .translation: return L10n.text("settings.sidebar.languages")
        case .service: return L10n.text("settings.sidebar.services")
        case .speech: return L10n.text("settings.sidebar.speech")
        case .general: return L10n.text("settings.sidebar.basics")
        case .about: return L10n.text("settings.sidebar.about")
        default: return title
        }
    }
}

enum SettingsNavigationGroup: String, CaseIterable, Identifiable {
    case translation, general
    var id: Self { self }
    var title: String {
        switch self {
        case .translation: return L10n.text("translationGroup")
        case .general: return L10n.text("general")
        }
    }
    var sections: [SettingsSection] {
        switch self {
        case .translation: return [.translation, .service, .speech, .history]
        case .general:
#if DEBUG || SEVEN_DEVELOPMENT
            return [.general, .about, .diagnostics]
#else
            return [.general, .about]
#endif
        }
    }
}

struct SettingsView: View {
    @ObservedObject var model: TranslationModel
    @ObservedObject var replacementHotKeyManager: HotKeyManager
    @ObservedObject var inputHotKeyManager: HotKeyManager
    @ObservedObject var hotKeyManager: HotKeyManager
    @ObservedObject var launchAtLogin: LaunchAtLoginController
    @ObservedObject var history: HistoryStore
    @ObservedObject var dictionaryManager: ECDictionaryManager
    let diagnostics: DiagnosticLogging
    let sectionRequests: CurrentValueSubject<SettingsSection?, Never>

    @ObservedObject var interfaceLanguage = InterfaceLanguageState.shared
    @State private var selection: SettingsSection = .translation
    @State var selectedService: TranslationProviderID?
    @StateObject var serviceEditor = SettingsServiceDraft()
    let pageFeedback = SettingsPageFeedback()
    @State var apiKeyFocused = false
    @State var serviceLoadIssue: LocalizedMessage?
    var serviceMessage: String? { (pageFeedback.serviceOperation?.message ?? serviceLoadIssue)?.text }
    var serviceMessageIsError: Bool { pageFeedback.serviceOperation?.isError ?? (serviceLoadIssue != nil) }
    @State var isLoadingModels = false
    @State var modelCatalogIssue: LocalizedMessage?
    var modelCatalogMessage: String? { modelCatalogIssue?.text }
    @State var modelCatalogMessageIsError = false
    @State var modelCatalogRequestID: UUID?
    @State var modelCatalogSourceRevision: UUID?
    @State var addingService = false
    @State var deletingService = false
    @State var recordingInputShortcut = false
    @State var recordingReplacementShortcut = false
    var themeManager = ThemeManager.shared
    @ObservedObject var contentFontSize = ContentFontSize.shared
    @State var panelPlacement = PanelPlacementMode.stored()
    @State var recordingShortcut = false
#if DEBUG || SEVEN_DEVELOPMENT
    @State var diagnosticText = ""
    @State var confirmingLogClear = false
#endif
    @State var confirmingDictionaryDelete = false

    var allHotKeyManagers: [HotKeyManager] { [inputHotKeyManager, hotKeyManager, replacementHotKeyManager] }

    /// The settings window hosts this in `ChromeHostingView`, which supplies the chrome-scoped theme.
    var body: some View { navigation }

    private var navigation: some View {
        splitNavigation
            .onReceive(sectionRequests.compactMap { $0 }) { section in
                sectionRequests.send(nil)
                sidebarSelection.wrappedValue = section
            }
            .alert(L10n.text("saveChangesToThisService"), isPresented: $serviceEditor.confirmsDeparture) {
                Button(L10n.text("save")) { saveServiceAndDepart() }
                Button(L10n.text("donTSave"), role: .destructive) { serviceEditor.discardAndDepart() }
                Button(L10n.text("cancel"), role: .cancel) { serviceEditor.cancelDeparture() }
            } message: {
                Text(L10n.text("thisServiceHasUnsavedChanges"))
            }
#if DEBUG || SEVEN_DEVELOPMENT
            .task(id: selection) {
                if selection == .diagnostics { await refreshDiagnostics() }
            }
            .confirmationDialog("清空本地诊断日志？", isPresented: $confirmingLogClear) {
                Button("清空日志", role: .destructive) {
                    Task { await diagnostics.clear(); await refreshDiagnostics() }
                }
                Button("取消", role: .cancel) {}
            }
#endif
            .confirmationDialog(L10n.text("deleteTheOfflineECDICTDictionary"), isPresented: $confirmingDictionaryDelete) {
                Button(L10n.text("deleteDictionary"), role: .destructive) {
                    model.setServiceEnabled(.ecdict, enabled: false)
                    dictionaryManager.delete()
                }
                Button(L10n.text("cancel"), role: .cancel) {}
            }
    }

    private var splitNavigation: some View {
        NavigationSplitView {
            sidebarContent
        } detail: {
            detailContent
        }
        .frame(minWidth: Design.Settings.windowWidth, maxWidth: Design.Settings.windowWidth,
               minHeight: Design.Settings.minimumHeight)
        .onAppear {
            dictionaryManager.refresh()
            if selectedService == nil { selectedService = model.serviceInstances.first?.id }
            prepareServiceDraft()
        }
        .onChange(of: selectedService) { prepareServiceDraft() }
        .overlay {
            SettingsServiceCloseGuard { window in
                guard serviceEditor.hasChanges else { return true }
                serviceEditor.requestDeparture { window.performClose(nil) }
                return false
            } onClose: {
                clearPageFeedback()
                launchAtLogin.refresh()
            }
            .frame(width: 0, height: 0)
        }
        .environment(\.locale, L10n.locale)
    }

    private func requestSettingsDeparture(_ action: @escaping () -> Void) {
        serviceEditor.requestDeparture(action)
    }

    private var sidebarSelection: Binding<SettingsSection> {
        Binding(get: { selection }, set: { next in
            guard next != selection else { return }
            requestSettingsDeparture {
                clearPageFeedback()
                if selection == .general || next == .general { launchAtLogin.refresh() }
                selection = next
            }
        })
    }

    private var sidebarContent: some View {
        let language = L10n.language
        return List(selection: sidebarSelection) {
            ForEach(SettingsNavigationGroup.allCases) { group in
                Section {
                    ForEach(group.sections) { section in
                        HStack(spacing: Design.Space.s) {
                            section.sidebarIcon
                            Text(section.sidebarTitle)
                        }
                        .themeSidebarRow(selected: section == selection).tag(section)
                    }
                } header: {
                    Text(group.title)
                        .font(Design.Text.note.font)
                        .foregroundStyle(ThemeStyle.nativeSecondary)
                }
            }
        }
        .listStyle(.sidebar)
        .themeSidebar()
        // Rebuild the native list's titles and rows when the language changes; the selected pane is owned by the settings window.
        .id(language)
        .navigationSplitViewColumnWidth(
            min: Design.Settings.navigationWidth,
            ideal: Design.Settings.navigationWidth,
            max: Design.Settings.navigationWidth
        )
        .toolbar(removing: .sidebarToggle)
    }

    private var detailContent: some View {
        let title = selection.title
        // Transparent title bar does not obscure scrolled content, and the detail area clips to its own bounds.
        return detail.clipped().themeDetailSurface().navigationTitle(title)
            .settingsOverlayScrollbars()
            .toolbar {
                if #available(macOS 26, *) {
                    pageTitleItem(title).sharedBackgroundVisibility(.hidden)
                } else {
                    pageTitleItem(title)
                }
            }
    }

    private func clearPageFeedback() {
        pageFeedback.clear()
        apiKeyFocused = false
        cancelModelCatalogRequest()
        model.clearConfigurationTestResult()
    }

    private func pageTitleItem(_ title: String) -> some ToolbarContent {
        let palette = themeManager.chromePalette
        return ToolbarItem(id: "settings.pageTitle", placement: .navigation) {
            Text(title)
                .font(Design.Text.settingsPageTitle.font)
                .foregroundStyle(ThemeStyle.nativePrimary)
                .environment(\.theme, palette)
                .padding(.leading, Design.Settings.toolbarTitleLeadingPadding)
                .accessibilityAddTraits(.isHeader)
        }
    }

    @ViewBuilder private var detail: some View {
        switch selection {
        case .general: generalPane
        case .translation: translationPane
        case .history: historyPane
        case .about: aboutPane
        case .service: servicePane
        case .speech: speechPane
#if DEBUG || SEVEN_DEVELOPMENT
        case .diagnostics: diagnosticsPane
#endif
        }
    }

}
