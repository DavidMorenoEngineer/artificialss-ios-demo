import ComposableArchitecture
import ConcurrencyExtras
import XCTest
@testable import ArtificialssDemo

@MainActor
final class ProductDetailFeatureTests: XCTestCase {
    private let product = PortfolioClient.mockProducts[3] // CryptoAlly.dev

    private func filledForm() -> ContactFeature.State {
        var form = ContactFeature.State(product: product)
        form.name = "Ana Mora"
        form.email = "ana@example.com"
        form.message = "We'd like a walkthrough for our team."
        return form
    }

    func testViewProjectOpensTheProductURL() async {
        let opened = LockIsolated<[URL]>([])
        let store = TestStore(initialState: ProductDetailFeature.State(product: product)) {
            ProductDetailFeature()
        } withDependencies: {
            $0.openURL = OpenURLEffect { url in opened.withValue { $0.append(url) }; return true }
        }
        await store.send(.viewProjectTapped)
        XCTAssertEqual(opened.value, [URL(string: "https://www.cryptoally.dev")!])
    }

    func testRequestADemoPresentsTheForm() async {
        let store = TestStore(initialState: ProductDetailFeature.State(product: product)) { ProductDetailFeature() }
        await store.send(.contactTapped) {
            $0.contact = ContactFeature.State(product: self.product)
        }
        XCTAssertEqual(store.state.contact?.topic, .demo)
        await store.send(.contact(.presented(.cancelTapped)))
        await store.receive(\.contact.presented.delegate.cancelled) { $0.contact = nil }
    }

    func testSendingClosesTheFormAndShowsAToastForThreeSeconds() async {
        let clock = TestClock()
        var initial = ProductDetailFeature.State(product: product)
        initial.contact = filledForm()
        let store = TestStore(initialState: initial) {
            ProductDetailFeature()
        } withDependencies: {
            $0.contactClient = .mock()
            $0.continuousClock = clock
        }

        await store.send(.contact(.presented(.submitTapped))) {
            $0.contact?.showsErrors = true
            $0.contact?.isSending = true
        }
        await store.receive(\.contact.presented.sendResponse.success) { $0.contact?.isSending = false }
        await store.receive(\.contact.presented.delegate.sent) {
            $0.contact = nil
            $0.toast = "Thanks, Ana — the lab will reply to ana@example.com about CryptoAlly.dev."
        }
        await clock.advance(by: .seconds(3))
        await store.receive(\.toastDismissed) { $0.toast = nil }
    }

    func testExpandAndCloseImmersive() async {
        let store = TestStore(initialState: ProductDetailFeature.State(product: product)) { ProductDetailFeature() }
        await store.send(.expandTapped) { $0.isImmersive = true }
        await store.send(.binding(.set(\.isImmersive, false))) { $0.isImmersive = false }
    }
}

@MainActor
final class ContactFeatureTests: XCTestCase {
    private let product = PortfolioClient.mockProducts[0] // Lettras.org

    func testEmptyFormShowsErrorsAndSendsNothing() async {
        // No contactClient override: reaching it would fail the test.
        let store = TestStore(initialState: ContactFeature.State(product: product)) { ContactFeature() }
        XCTAssertNil(store.state.error(for: .name), "errors stay hidden until the first submit")

        await store.send(.submitTapped) { $0.showsErrors = true }
        XCTAssertEqual(store.state.error(for: .name), "Tell us your name.")
        XCTAssertEqual(store.state.error(for: .email), "Add an email so the lab can reply.")
        XCTAssertEqual(store.state.error(for: .message), "Write at least 10 characters.")
    }

    func testErrorsClearAsTheUserFixesThem() async {
        let store = TestStore(initialState: ContactFeature.State(product: product)) { ContactFeature() }
        await store.send(.submitTapped) { $0.showsErrors = true }
        await store.send(.binding(.set(\.name, "Luis"))) { $0.name = "Luis" }
        await store.send(.binding(.set(\.email, "luis@"))) { $0.email = "luis@" }
        XCTAssertNil(store.state.error(for: .name))
        XCTAssertEqual(store.state.error(for: .email), "That email doesn’t look right.")
        await store.send(.binding(.set(\.email, "luis@school.cr"))) { $0.email = "luis@school.cr" }
        XCTAssertNil(store.state.error(for: .email))
        await store.send(.binding(.set(\.message, "Too short"))) { $0.message = "Too short" }
        XCTAssertNotNil(store.state.error(for: .message))
        await store.send(.binding(.set(\.message, "Word searches for my class"))) { $0.message = "Word searches for my class" }
        XCTAssertTrue(store.state.isValid)
    }

    func testEmailValidation() {
        XCTAssertTrue(ContactFeature.State.isValidEmail("ana@example.com"))
        XCTAssertTrue(ContactFeature.State.isValidEmail("a.b+lab@uni.ac.cr"))
        XCTAssertFalse(ContactFeature.State.isValidEmail("ana@example"))
        XCTAssertFalse(ContactFeature.State.isValidEmail("ana example.com"))
        XCTAssertFalse(ContactFeature.State.isValidEmail("@example.com"))
    }

    func testSubmitSendsATrimmedRequest() async {
        let sent = LockIsolated<ContactRequest?>(nil)
        var initial = ContactFeature.State(product: product)
        initial.topic = .info
        initial.name = "  Luis Vargas "
        initial.email = " luis@school.cr "
        initial.organization = "   "
        initial.message = "Vocabulary sheets for 6th grade."
        let store = TestStore(initialState: initial) {
            ContactFeature()
        } withDependencies: {
            $0.contactClient.send = { request in sent.setValue(request); return "ok" }
        }
        await store.send(.submitTapped) {
            $0.showsErrors = true
            $0.isSending = true
        }
        await store.receive(\.sendResponse.success) { $0.isSending = false }
        await store.receive(\.delegate.sent)
        XCTAssertEqual(sent.value, ContactRequest(
            productID: "lettras", productName: "Lettras.org", topic: .info,
            name: "Luis Vargas", email: "luis@school.cr", organization: nil,
            message: "Vocabulary sheets for 6th grade."))
    }

    func testFailureKeepsTheFormOpenWithAMessage() async {
        var initial = ContactFeature.State(product: product)
        initial.name = "Luis"
        initial.email = "luis@school.cr"
        initial.message = "Vocabulary sheets for 6th grade."
        let store = TestStore(initialState: initial) {
            ContactFeature()
        } withDependencies: {
            $0.contactClient.send = { _ in throw URLError(.timedOut) }
        }
        await store.send(.submitTapped) {
            $0.showsErrors = true
            $0.isSending = true
        }
        await store.receive(\.sendResponse.failure) {
            $0.isSending = false
            $0.sendError = "Couldn’t send your request. Please try again."
        }
        // Editing clears the message.
        await store.send(.binding(.set(\.message, "Vocabulary sheets for 7th grade."))) {
            $0.message = "Vocabulary sheets for 7th grade."
            $0.sendError = nil
        }
    }

    func testMockClientConfirmsWithFirstNameAndProduct() async throws {
        let message = try await ContactClient.mock().send(ContactRequest(
            productID: "papasar", productName: "Papasar.cr", topic: .demo,
            name: "María José Rojas", email: "mj@colegio.cr", organization: nil, message: "Hola"))
        XCTAssertEqual(message, "Thanks, María — the lab will reply to mj@colegio.cr about Papasar.cr.")
    }
}
