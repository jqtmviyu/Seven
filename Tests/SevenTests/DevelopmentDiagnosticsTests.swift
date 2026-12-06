import XCTest
@testable import Seven

final class DevelopmentDiagnosticsTests: XCTestCase {
    func testBuildChannelControlsDiagnosticsNavigation() throws {
#if DEBUG || SEVEN_DEVELOPMENT
        let expected = true
#else
        let expected = false
#endif
        XCTAssertEqual(SettingsNavigationGroup.general.sections.contains { $0.rawValue == "diagnostics" }, expected,
                       "开发变体即便使用 Release 优化也应显示诊断，正式发布才隐藏")
        XCTAssertEqual(SettingsSection.allCases.contains { $0.rawValue == "diagnostics" }, expected)
    }
}
