import AppKit
import Foundation
import XCTest

extension XCTestCase {
    func isolatedDefaults(suiteName: String = "SevenTests." + UUID().uuidString) -> UserDefaults? {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return nil }
        addTeardownBlock { defaults.removePersistentDomain(forName: suiteName) }
        return defaults
    }
}

/// Flattens AppKit view trees so tests can find hosted controls without depending on layout structure.
@MainActor
func viewDescendants(of view: NSView) -> [NSView] {
    view.subviews + view.subviews.flatMap { viewDescendants(of: $0) }
}

