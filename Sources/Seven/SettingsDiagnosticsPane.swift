#if DEBUG || SEVEN_DEVELOPMENT
import SwiftUI
import AppKit

extension SettingsView {
    var diagnosticsPane: some View {
        SettingsForm {
            SettingsGroup("本地日志") {
                SettingsButtonRow("日志文件") {
                    Button("在访达中显示") { NSWorkspace.shared.activateFileViewerSelecting([diagnostics.fileURL]) }
                }
                SettingsButtonRow("清空日志") {
                    Button("清空日志", role: .destructive) { confirmingLogClear=true }
                }
            } footer: { SettingsNote(text: "仅保存在本机 · 日志不含原文、译文或密钥") }
            SettingsGroup("记录") { SettingsLogRow(text: diagnosticText) }
            SettingsFooter("刷新", action: { Task { await refreshDiagnostics() } }) {
                EmptyView()
            }
        }
    }
    @MainActor func refreshDiagnostics() async { diagnosticText = await diagnostics.contents() }
}

private struct SettingsLogRow: View {
    let text: String
    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            Text(text.isEmpty ? "暂无诊断记录" : text).font(Design.Text.code.font).textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .topLeading)
        }.frame(minHeight: Design.Settings.logMinimumHeight)
    }
}
#endif
