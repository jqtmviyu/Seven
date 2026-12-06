import SwiftUI
import AppKit

extension SettingsView {
    var historyPane: some View {
        SettingsForm {
            SettingsGroup {
                SettingsToggleRow(L10n.text("saveHistory"), isOn: $history.isEnabled)
                SettingsFixedPickerRow(
                    title: L10n.text("history.retention"),
                    selection: $history.retention,
                    options: HistoryRetention.allCases.map { ($0, $0.title) }
                )
                SettingsButtonRow(L10n.text("history.title")) { Button(L10n.text("open")) { model.openHistory() } }
            }
        }
    }

    /// About shows the local version and a repository link; there is no online update check.
    var aboutPane: some View {
        SettingsForm {
            SettingsGroup {
                SettingsButtonRow(L10n.format("version", AppInfo.version)) {
                    EmptyView()
                }
                SettingsButtonRow("GitHub") {
                    Link(L10n.text("about.openGitHub"), destination: AppInfo.repositoryURL)
                }
            }
        }
    }
}
