import XCTest

final class PlayerTests: AppTestCase {
    /// Plays the stream and moves it to the floating window and back.
    func testPictureInPicture() throws {
        let start = app.buttons["Picture in Picture"]
        waitFor(start)
        app.buttons["Play"].tap()
        waitFor(app.buttons["Pause"])
        expectation(for: NSPredicate(format: "isEnabled == true"), evaluatedWith: start)
        waitForExpectations(timeout: 40)
        sleep(25) // the film starts with a black picture
        try screenshot("inline")

        start.tap()
        waitFor(app.buttons["Back to the app"])
        sleep(3)
        try screenshot("floating")
        XCUIDevice.shared.press(.home)
        sleep(4)
        try screenshot("home")
    }
}
