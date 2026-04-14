import XCTest

class SubtitleMaskUITests: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    func testAppLaunch() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["字幕遮挡器"].exists)
    }

    func testToggleButtonExists() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["开启遮挡"].exists)
    }

    func testEffectButtonExists() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["效果"].exists)
    }

    func testPositionButtonExists() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["位置"].exists)
    }
}
