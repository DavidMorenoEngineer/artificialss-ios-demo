import XCTest

/// Scripted walkthroughs used to record the demo videos — no human input.
/// `tool/record_demo.sh` runs one of these while `simctl io recordVideo` is capturing.
/// They append `START` / `END` epoch timestamps to the file named by `DEMO_MARKERS`
/// (passed as `TEST_RUNNER_DEMO_MARKERS`) so the script can trim the footage to the tour.
final class DemoTourUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        XCTAssertTrue(element("product.lettras").waitForExistence(timeout: 15), "portfolio never loaded")
    }

    // MARK: iPhone

    func testPhoneTour() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .phone, "iPhone only")
        mark("START")
        pause(3)

        // Filter by area, then by status
        element("area.conservation").tap(); pause(1.8)
        element("area.education").tap(); pause(1.5)
        element("area.all").tap(); pause(0.8)
        element("status.alpha").tap(); pause(1.8)
        element("status.alpha").tap(); pause(0.8)

        // Scroll the list under the translucent bar
        app.swipeUp(velocity: .slow); pause(1.2)
        app.swipeUp(velocity: .slow); pause(1.2)
        app.swipeDown(velocity: .fast); app.swipeDown(velocity: .fast); pause(1)

        // Search across names, descriptions and stacks
        let search = app.textFields["search.field"]
        search.tap()
        search.typeText("rust"); pause(2)
        app.buttons["Clear search"].tap(); pause(1)
        dismissKeyboard()

        // Open a product, read it, request a demo
        element("product.lettras").tap(); pause(2)
        app.swipeUp(velocity: .slow); pause(1.5)
        app.swipeUp(velocity: .slow); pause(1.5)
        app.swipeDown(velocity: .fast); pause(1)
        fillContactForm()

        // Full-screen presentation
        app.buttons["detail.fullscreen"].tap(); pause(3.5)
        app.buttons["immersive.close"].tap(); pause(1.5)

        // Back to the list, open another product
        goBack(); pause(1.5)
        element("product.papasar").tap(); pause(2.5)
        goBack(); pause(1.5)
        mark("END")
    }

    // MARK: iPad

    func testPadTour() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad, "iPad only")
        mark("START")
        pause(3)

        // Pick products in the sidebar
        element("product.cryptoally").tap(); pause(2)
        element("product.leyreal").tap(); pause(2)

        // Filter, then search
        element("area.conservation").tap(); pause(1.8)
        element("product.antiquantum").tap(); pause(2)
        element("area.all").tap(); pause(1)
        let search = app.searchFields.firstMatch
        search.tap()
        search.typeText("teachers"); pause(2)
        element("product.lettras").tap(); pause(2)
        app.buttons["Cancel"].firstMatch.tap(); pause(1.2)

        // Request a demo, then full screen
        fillContactForm()
        app.buttons["detail.fullscreen"].tap(); pause(3.5)
        app.buttons["immersive.close"].tap(); pause(1.5)

        // Browse a couple more products in the sidebar
        element("product.papasar").tap(); pause(2.5)
        element("product.marca").tap(); pause(2.5)

        mark("END")
    }

    // MARK: Helpers

    /// Opens the contact sheet, shows the validation, fills it in and sends it.
    private func fillContactForm() {
        app.buttons["detail.contact"].tap(); pause(1.5)
        app.buttons["contact.submit"].tap(); pause(1.8)
        XCTAssertTrue(element("contact.name.error").exists, "validation should show before sending")

        type("Ana Mora", into: "contact.name")
        type("ana@example.com", into: "contact.email")
        type("A walkthrough for our school, please.", into: "contact.message")
        app.buttons["keyboard.done"].firstMatch.tap(); pause(0.8)
        app.buttons["contact.submit"].tap()
        XCTAssertTrue(element("toast").waitForExistence(timeout: 5), "confirmation toast never appeared")
        pause(3)
    }

    private func type(_ text: String, into id: String) {
        let field = element(id)
        field.tap()
        field.typeText(text)
        pause(0.6)
    }

    /// Taps the navigation bar's back button once it exists; slow CI simulators can still be pushing the page.
    private func goBack() {
        let back = app.navigationBars.buttons["BackButton"].firstMatch
        if back.waitForExistence(timeout: 15) { back.tap() } else { app.navigationBars.buttons.element(boundBy: 0).tap() }
    }

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func dismissKeyboard() {
        if app.keyboards.count > 0, app.keyboards.buttons["Return"].exists {
            app.keyboards.buttons["Return"].tap()
        } else if app.keyboards.count > 0 {
            app.swipeDown()
        }
    }

    /// Simulator processes share the host filesystem, so the script can read this directly.
    private func mark(_ name: String) {
        let path = ProcessInfo.processInfo.environment["DEMO_MARKERS"] ?? "/tmp/artificialss_demo_markers.txt"
        let line = "\(name) \(Date().timeIntervalSince1970)\n"
        if let handle = FileHandle(forWritingAtPath: path) {
            handle.seekToEndOfFile(); handle.write(Data(line.utf8)); try? handle.close()
        } else {
            try? line.write(toFile: path, atomically: true, encoding: .utf8)
        }
    }

    /// Real-time wait so the recording shows each state long enough to read.
    private func pause(_ seconds: TimeInterval) {
        Thread.sleep(forTimeInterval: seconds)
    }
}
