import XCTest

final class CommerceJourneyTests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    private func login(_ app: XCUIApplication, password: String = "demo") {
        let user = app.textFields["username"]
        XCTAssertTrue(user.waitForExistence(timeout: 10))
        user.tap()
        user.typeText("demo")
        let secret = app.secureTextFields["password"]
        secret.tap()
        secret.typeText(password)
        app.buttons["sign-in"].tap()
    }

    func testInvalidLogin() {
        let app = XCUIApplication()
        app.launch()
        login(app, password: "wrong")
        XCTAssertTrue(app.staticTexts["login-error"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["catalog"].exists)
    }

    func testCartAndCheckout() {
        let app = XCUIApplication()
        app.launch()
        login(app)
        XCTAssertTrue(app.staticTexts["catalog"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["checkout"].isEnabled)
        app.buttons["add-item"].tap()
        app.buttons["add-item"].tap()
        XCTAssertEqual(app.staticTexts["cart-count"].label, "Cart: 2")
        app.buttons["remove-item"].tap()
        XCTAssertEqual(app.staticTexts["cart-count"].label, "Cart: 1")
        app.buttons["checkout"].tap()
        XCTAssertTrue(app.staticTexts["confirmation"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["cart-count"].label, "Cart: 0")
    }

    func testSignOutResetsSession() {
        let app = XCUIApplication()
        app.launch()
        login(app)
        XCTAssertTrue(app.buttons["add-item"].waitForExistence(timeout: 5))
        app.buttons["add-item"].tap()
        app.buttons["sign-out"].tap()
        XCTAssertTrue(app.textFields["username"].waitForExistence(timeout: 5))
        login(app)
        XCTAssertTrue(app.staticTexts["cart-count"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["cart-count"].label, "Cart: 0")
    }

    func testLoginAccessibilityDescriptions() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.textFields["username"].waitForExistence(timeout: 10))
        try app.performAccessibilityAudit(for: [.sufficientElementDescription])
    }

    func testApplicationLaunchPerformance() {
        let app = XCUIApplication()
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            app.launch()
            app.terminate()
        }
    }
}
