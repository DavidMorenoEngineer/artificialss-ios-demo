import ComposableArchitecture
import ConcurrencyExtras
import XCTest
@testable import ArtificialssDemo

@MainActor
final class PortfolioFeatureTests: XCTestCase {
    private let mock = PortfolioClient.mockProducts
    private var lettras: Product { mock[0] }
    private var cryptoAlly: Product { mock[3] }

    private var mockList: IdentifiedArrayOf<Product> { IdentifiedArray(uniqueElements: mock) }

    /// State as it looks after a successful load.
    private func loadedState() -> PortfolioFeature.State {
        var state = PortfolioFeature.State()
        state.products = mockList
        state.phase = .loaded
        return state
    }

    // MARK: Catalog

    func testCatalogHasTheNineProductsFromTheSite() {
        XCTAssertEqual(mock.map(\.name), [
            "Lettras.org", "Papasar.cr", "Antiquantum.eco", "CryptoAlly.dev", "Leyreal.com", "LeyReal API",
            "Marca.eco", "Data Engineering & Automated Data Sourcing", "Linguistic Audit",
        ])
        XCTAssertEqual(Set(mock.map(\.id)).count, mock.count, "ids are unique")
        XCTAssertTrue(mock.allSatisfy { $0.url.scheme == "https" })
    }

    // MARK: Loading

    func testLoadsProductsFromClient() async {
        let store = TestStore(initialState: PortfolioFeature.State()) {
            PortfolioFeature()
        } withDependencies: {
            $0.portfolioClient.fetchAll = { PortfolioClient.mockProducts }
        }
        await store.send(.task)
        await store.receive(\.productsResponse.success) {
            $0.products = self.mockList
            $0.phase = .loaded
        }
    }

    func testFailureShowsMessageAndRetryRecovers() async {
        let attempts = LockIsolated(0)
        let store = TestStore(initialState: PortfolioFeature.State()) {
            PortfolioFeature()
        } withDependencies: {
            // Fails the first time, then recovers — one closure, so the retry can't race a dependency swap.
            $0.portfolioClient.fetchAll = {
                if attempts.withValue({ $0 += 1; return $0 }) == 1 { throw URLError(.notConnectedToInternet) }
                return PortfolioClient.mockProducts
            }
        }
        await store.send(.task)
        await store.receive(\.productsResponse.failure) {
            $0.phase = .failed("We couldn’t load the portfolio right now.")
        }

        await store.send(.retryTapped) { $0.phase = .loading }
        await store.receive(\.productsResponse.success) {
            $0.products = self.mockList
            $0.phase = .loaded
        }
    }

    // MARK: Search and filter

    func testSearchMatchesNameDescriptionAndTags() {
        var state = loadedState()
        state.query = "papasar"
        XCTAssertEqual(state.results.map(\.id), ["papasar", "data-engineering"]) // name; description
        state.query = "dioxus"            // stack / description
        XCTAssertEqual(state.results.map(\.id), ["cryptoally"])
        state.query = "inclusive language" // tag
        XCTAssertEqual(state.results.map(\.id), ["linguistic-audit"])
        state.query = "pollinator"         // description and highlights
        XCTAssertEqual(Set(state.results.map(\.id)), ["antiquantum", "marca"])
        state.query = "zzz"
        XCTAssertTrue(state.results.isEmpty)
    }

    func testAreaFilterAndClear() async {
        let store = TestStore(initialState: loadedState()) { PortfolioFeature() }
        await store.send(.binding(.set(\.areaFilter, .conservation))) { $0.areaFilter = .conservation }
        XCTAssertEqual(store.state.results.map(\.id), ["antiquantum", "marca"])
        XCTAssertTrue(store.state.isFiltering)

        await store.send(.binding(.set(\.areaFilter, .legal))) { $0.areaFilter = .legal }
        XCTAssertEqual(store.state.results.map(\.id), ["leyreal", "leyreal-api"])

        await store.send(.clearFiltersTapped) { $0.areaFilter = nil }
        XCTAssertEqual(store.state.results.count, 9)
        XCTAssertFalse(store.state.isFiltering)
    }

    func testStatusFilterCombinesWithAreaAndSearch() async {
        let store = TestStore(initialState: loadedState()) { PortfolioFeature() }
        await store.send(.binding(.set(\.statusFilter, .alpha))) { $0.statusFilter = .alpha }
        XCTAssertEqual(store.state.results.map(\.id), ["antiquantum", "cryptoally"])

        await store.send(.binding(.set(\.areaFilter, .fintech))) { $0.areaFilter = .fintech }
        XCTAssertEqual(store.state.results.map(\.id), ["cryptoally"])

        await store.send(.binding(.set(\.query, "rust"))) { $0.query = "rust" }
        XCTAssertEqual(store.state.results.map(\.id), ["cryptoally"])

        await store.send(.clearFiltersTapped) {
            $0.query = ""
            $0.areaFilter = nil
            $0.statusFilter = nil
        }
    }

    func testOnlyStatusesInTheCatalogGetAChip() {
        XCTAssertEqual(loadedState().availableStatuses, [.live, .liveBeta, .openBeta, .alpha, .comingSoon, .available])
        XCTAssertTrue(PortfolioFeature.State().availableStatuses.isEmpty)
    }

    // MARK: iPad detail pane

    func testSelectingAProductShowsAndReplacesItsPage() async {
        let store = TestStore(initialState: loadedState()) { PortfolioFeature() }

        await store.send(.productSelected("cryptoally")) {
            $0.detail = ProductDetailFeature.State(product: self.cryptoAlly)
        }
        // Selecting the same row again keeps the open page (and its state).
        await store.send(.productSelected("cryptoally"))
        await store.send(.productSelected("lettras")) {
            $0.detail = ProductDetailFeature.State(product: self.lettras)
        }
        await store.send(.productSelected(nil)) { $0.detail = nil }
    }

    func testSplitViewShowsTheFirstProductOnceLoaded() async {
        // Appears before the data arrives…
        let store = TestStore(initialState: PortfolioFeature.State()) {
            PortfolioFeature()
        } withDependencies: {
            $0.portfolioClient.fetchAll = { PortfolioClient.mockProducts }
        }
        await store.send(.splitViewAppeared) { $0.autoSelectsFirst = true }
        await store.send(.task)
        await store.receive(\.productsResponse.success) {
            $0.products = self.mockList
            $0.phase = .loaded
            $0.detail = ProductDetailFeature.State(product: self.lettras)
        }
    }

    func testSplitViewAppearingAfterLoadSelectsTheFirstProduct() async {
        let store = TestStore(initialState: loadedState()) { PortfolioFeature() }
        await store.send(.splitViewAppeared) {
            $0.autoSelectsFirst = true
            $0.detail = ProductDetailFeature.State(product: self.lettras)
        }
    }

    // MARK: Deep link

    func testPendingProductOpensOnceLoaded() async {
        let store = TestStore(
            initialState: PortfolioFeature.State(pendingProductID: "cryptoally", pendingFullScreen: true)
        ) {
            PortfolioFeature()
        } withDependencies: {
            $0.portfolioClient.fetchAll = { PortfolioClient.mockProducts }
        }
        // Stack element ids come from a generator the test closure does not share, so check them below.
        store.exhaustivity = .off
        await store.send(.task)
        await store.receive(\.productsResponse.success) {
            $0.phase = .loaded
            $0.pendingProductID = nil
            $0.detail = ProductDetailFeature.State(product: self.cryptoAlly, isImmersive: true)
        }
        XCTAssertEqual(store.state.path.count, 1)
        XCTAssertEqual(store.state.path.first?.product.id, "cryptoally")
        XCTAssertEqual(store.state.path.first?.isImmersive, true)
        XCTAssertNil(store.state.path.first?.contact)
    }

    func testPendingContactOpensTheForm() async {
        let store = TestStore(
            initialState: PortfolioFeature.State(pendingProductID: "lettras", pendingContact: true)
        ) {
            PortfolioFeature()
        } withDependencies: {
            $0.portfolioClient.fetchAll = { PortfolioClient.mockProducts }
        }
        store.exhaustivity = .off
        await store.send(.task)
        await store.receive(\.productsResponse.success)
        XCTAssertEqual(store.state.detail?.contact?.productName, "Lettras.org")
        XCTAssertEqual(store.state.path.first?.contact?.topic, .demo)
    }

    func testUnknownPendingProductIsIgnored() async {
        let store = TestStore(initialState: PortfolioFeature.State(pendingProductID: "nope")) {
            PortfolioFeature()
        } withDependencies: {
            $0.portfolioClient.fetchAll = { PortfolioClient.mockProducts }
        }
        await store.send(.task)
        await store.receive(\.productsResponse.success) {
            $0.products = self.mockList
            $0.phase = .loaded
        }
        XCTAssertTrue(store.state.path.isEmpty)
    }

    // MARK: One copy of the data

    func testReloadingKeepsTheOpenPageAndItsToast() async {
        var initial = loadedState()
        var page = ProductDetailFeature.State(product: cryptoAlly)
        page.toast = "Thanks, Ana — the lab will reply to ana@example.com about CryptoAlly.dev."
        initial.detail = page
        initial.path.append(page)

        let store = TestStore(initialState: initial) {
            PortfolioFeature()
        } withDependencies: {
            $0.portfolioClient.fetchAll = { PortfolioClient.mockProducts }
        }
        await store.send(.retryTapped) { $0.phase = .loading }
        // Nothing about the open pages changes: no state closure touches `detail` or `path`.
        await store.receive(\.productsResponse.success) { $0.phase = .loaded }
        XCTAssertEqual(store.state.detail?.toast, page.toast)
        XCTAssertEqual(store.state.path.first?.toast, page.toast)
    }

    // MARK: Child lifetime

    func testPoppingAPageCancelsItsPendingToastTimer() async {
        let clock = TestClock()
        var initial = loadedState()
        var page = ProductDetailFeature.State(product: cryptoAlly)
        var form = ContactFeature.State(product: cryptoAlly)
        form.name = "Ana Mora"
        form.email = "ana@example.com"
        form.message = "We'd like a walkthrough for our team."
        page.contact = form
        initial.path.append(page)

        let store = TestStore(initialState: initial) {
            PortfolioFeature()
        } withDependencies: {
            $0.contactClient = .mock()
            $0.continuousClock = clock
        }
        let id = store.state.path.ids[0]
        let thanks = "Thanks, Ana — the lab will reply to ana@example.com about CryptoAlly.dev."

        await store.send(.path(.element(id: id, action: .contact(.presented(.submitTapped))))) {
            $0.path[id: id]?.contact?.showsErrors = true
            $0.path[id: id]?.contact?.isSending = true
        }
        await store.receive(\.path[id: id].contact.presented.sendResponse.success) {
            $0.path[id: id]?.contact?.isSending = false
        }
        await store.receive(\.path[id: id].contact.presented.delegate.sent) {
            $0.path[id: id]?.contact = nil
            $0.path[id: id]?.toast = thanks
        }
        // The three-second dismissal timer is now running. Going back must cancel it; the
        // store would fail the test if an effect outlived its screen.
        await store.send(.path(.popFrom(id: id))) { $0.path = StackState() }
    }
}
