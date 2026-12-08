import XCTest

final class AppStoreSnapshotsWatchUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true

        app = XCUIApplication()

        // Setup snapshot
        setupSnapshot(app)

        // Pass flag to disable animations and other things not needed for tests
        app.launchArguments += ["enable-testing"]

        // Pretent we're running for previews to use `previewValue` dependencies
        // could not find other way to reliably override dependences for UI tests
        app.launchEnvironment["SWIFT_DEPENDENCIES_CONTEXT"] = "preview"
    }

    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }

    func testAppStoreSnapshots() throws {
        // Start the app
        app.launch()

        // Snapshot pinned
        _ = app.staticTexts["151004"].waitForExistence(timeout: 5)
        snapshot("1_Pinned-Light")

        // Snapshot groups
        app.swipeLeft()
        _ = app.buttons["151004"].firstMatch.waitForExistence(timeout: 5)
        snapshot("3_Groups")

        // Snapshot lecturers
        app.swipeLeft()
        _ = app.buttons["Куликов Святослав Святославович"].firstMatch.waitForExistence(timeout: 5)
        snapshot("4_Lecturers")

        // Snapshot settings
        app.swipeLeft()
        snapshot("5_Settings")
    }
}
