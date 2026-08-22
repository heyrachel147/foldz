import XCTest

final class ScreenshotUITest: XCTestCase {
    var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        app = XCUIApplication()
        app.launchArguments = ["--reset-onboarding"]
        app.launch()
    }

    override func tearDown() {
        app.terminate()
        super.tearDown()
    }

    func testLightModeScreenshots() {
        // Welcome -> Income -> EnvelopeSetup
        inputIncomeAndContinue()

        let welcomeScreenshot = addUIInterruptionMonitor(withDescription: "welcome") { _ in true }
        captureScreenshot(named: "01_welcome_light")
        removeUIInterruptionMonitor(welcomeScreenshot)

        captureScreenshot(named: "02_envelope_setup_light")
    }

    func testDarkModeScreenshots() {
        // Switch to dark mode via app setting or UI automation
        switchToDarkMode()

        // Welcome -> Income -> EnvelopeSetup
        inputIncomeAndContinue()

        captureScreenshot(named: "03_welcome_dark")
        captureScreenshot(named: "04_envelope_setup_dark")
    }

    private func inputIncomeAndContinue() {
        // Tap 1 first (income keypad)
       XCUIApplication().buttons["1"].tap()
        XCUIApplication().buttons["0"].tap()
        XCUIApplication().buttons["0"].tap()
        XCUIApplication().buttons["0"].tap()
        XCUIApplication().buttons["0"].tap()
        XCUIApplication().buttons["0"].tap()
        XCUIApplication().buttons["0"].tap()

        // Scroll to see continue button
       XCUIApplication().scrollViews.firstMatch.swipeUp()

        // Tap Continue
        let continueBtn = XCUIApplication().buttons["Continue"]
        continueBtn.tap()
    }

    private func switchToDarkMode() {
        // Navigate to settings and toggle dark mode via UI
        // Or set via app's internal appearance override
    }

    private func captureScreenshot(named name: String) {
        let snapshot = XCUIScreen.main.snapshot()
        let attachment = XCTAttachment(snapshot: snapshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
