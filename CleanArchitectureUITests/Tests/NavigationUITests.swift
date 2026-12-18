import XCTest

final class NavigationUITests: BaseUITestCase {
    func testOrdersRouteShowsEmptyState() {
        app.buttons["open_orders"].tap()

        XCTAssertTrue(app.staticTexts["No orders available"].waitForExistence(timeout: 5))
    }

    func testSettingsRouteChangesDarkAppearancePreference() {
        app.buttons["open_settings"].tap()

        let darkModeToggle = app.switches["settings_dark_mode_toggle"]
        XCTAssertTrue(darkModeToggle.waitForExistence(timeout: 5))
        let previousValue = darkModeToggle.value as? String
        darkModeToggle.tap()
        XCTAssertNotEqual(darkModeToggle.value as? String, previousValue)
    }

    func testDetailRouteShowsRequestedIdentifier() {
        app.buttons["open_detail"].tap()

        XCTAssertTrue(app.staticTexts["Detail 1001"].waitForExistence(timeout: 5))
    }
}
