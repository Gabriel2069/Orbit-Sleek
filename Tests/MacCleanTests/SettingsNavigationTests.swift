import XCTest
@testable import MacClean

final class SettingsNavigationTests: XCTestCase {
    func testSettingsDeepLinkRoundTrips() {
        XCTAssertEqual(SidebarItem.settings.deepLinkID, "settings")
        XCTAssertEqual(SidebarItem(deepLinkID: "settings"), .settings)
    }

    func testResidentControlsAreNotExposed() throws {
        let source = try settingsPageSource()
        XCTAssertFalse(source.contains("launchAtLogin = loginLauncher.refreshStatus()"))
        XCTAssertFalse(source.contains("isOn: launchAtLoginBinding"))
        XCTAssertFalse(source.contains("isOn: $showMenuBarWidget"))
        XCTAssertTrue(source.contains("Runs only while in use"))
    }

    /// Settings is opened from the pinned footer, never from the scrolling
    /// section list. If it leaks into a section the sidebar shows it twice.
    func testSettingsExcludedFromSidebarSections() {
        let listed = SidebarSection.allCases.flatMap(\.items)
        XCTAssertFalse(listed.contains(.settings))
        XCTAssertTrue(SidebarItem.allCases.contains(.settings))
    }

    /// Existing module rows must be unaffected by the items filter.
    func testExistingSectionsStillListTheirItems() {
        XCTAssertEqual(SidebarSection.main.items, [.smartScan])
        XCTAssertTrue(SidebarSection.cleanup.items.contains(.systemJunk))
        XCTAssertTrue(SidebarSection.files.items.contains(.shredder))
    }

    func testCompactDomainsCoverEveryAvailableToolExactlyOnce() {
        let tools = SidebarSection.allCases.flatMap(\.items)
        XCTAssertEqual(SidebarSection.allCases.count, 6)
        XCTAssertEqual(Set(tools), Set(SidebarItem.allCases.filter { $0.isSleekAvailable && $0 != .settings }))
        XCTAssertEqual(tools.count, Set(tools).count)
        XCTAssertTrue(SidebarSection.allCases.allSatisfy { !$0.items.isEmpty })
    }

    private func settingsPageSource() throws -> String {
        let sourceURL = URL(filePath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appending(path: "Sources/MacClean/Views/Settings/SettingsPageView.swift")
        return try String(contentsOf: sourceURL, encoding: .utf8)
    }
}
