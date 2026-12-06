import Foundation

/// No in-app updates here; this only holds the repository URL and version the About pane shows.
enum AppInfo {
    static let repositoryURL = URL(string: "https://github.com/jqtmviyu/Seven")!

    static var version: String {
        let release = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? L10n.text("developmentBuild")
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? L10n.text("developmentBuild")
        return "\(release) (\(build))"
    }
}
