import ComposableArchitecture
import Foundation

@Reducer
struct PortfolioFeature {
    @ObservableState
    struct State: Equatable {
        enum Phase: Equatable {
            case loading
            case loaded
            case failed(String)
        }

        var phase: Phase = .loading
        /// The single copy of the catalog. Everything else is derived from it.
        var products: IdentifiedArrayOf<Product> = []
        var query = ""
        var areaFilter: Area?
        var statusFilter: Status?
        /// iPhone: product pages pushed onto the navigation stack. A child lives while its screen does.
        var path = StackState<ProductDetailFeature.State>()
        /// iPad: the product shown in the detail pane. Selecting another replaces it.
        @Presents var detail: ProductDetailFeature.State?
        /// Set once the split view is on screen, so the first product is shown by default.
        var autoSelectsFirst = false
        /// Open this product as soon as the catalog has loaded (a deep link).
        var pendingProductID: Product.ID?
        var pendingFullScreen = false
        var pendingContact = false

        var results: [Product] {
            Array(products.filter { product in
                product.matches(query)
                    && (areaFilter.map { product.area == $0 } ?? true)
                    && (statusFilter.map { product.status == $0 } ?? true)
            })
        }

        /// Only the statuses that occur in the catalog get a chip.
        var availableStatuses: [Status] {
            Status.allCases.filter { status in products.contains { $0.status == status } }
        }

        var isFiltering: Bool {
            areaFilter != nil || statusFilter != nil || !query.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }

    enum Action: BindableAction {
        case binding(BindingAction<State>)
        case task
        case retryTapped
        case productsResponse(Result<[Product], any Error>)
        case clearFiltersTapped
        case productSelected(Product.ID?)
        case splitViewAppeared
        case path(StackActionOf<ProductDetailFeature>)
        case detail(PresentationAction<ProductDetailFeature.Action>)
    }

    @Dependency(\.portfolioClient) var portfolioClient

    var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .binding, .path, .detail:
                return .none

            case .task, .retryTapped:
                state.phase = .loading
                return .run { send in
                    do {
                        await send(.productsResponse(.success(try await portfolioClient.fetchAll())))
                    } catch {
                        await send(.productsResponse(.failure(error)))
                    }
                }

            case .productsResponse(.success(let products)):
                state.products = IdentifiedArray(uniqueElements: products)
                state.phase = .loaded
                if let id = state.pendingProductID, let product = state.products[id: id] {
                    state.pendingProductID = nil
                    var page = ProductDetailFeature.State(product: product, isImmersive: state.pendingFullScreen)
                    if state.pendingContact { page.contact = ContactFeature.State(product: product) }
                    // Whichever layout is on screen (stack or split view) shows its own copy.
                    state.path.append(page)
                    state.detail = page
                } else if state.autoSelectsFirst, state.detail == nil, let first = state.products.first {
                    state.detail = ProductDetailFeature.State(product: first)
                }
                return .none

            case .productsResponse(.failure):
                state.phase = .failed("We couldn’t load the portfolio right now.")
                return .none

            case .clearFiltersTapped:
                state.query = ""
                state.areaFilter = nil
                state.statusFilter = nil
                return .none

            case .productSelected(let id):
                guard id != state.detail?.id else { return .none }
                state.detail = id.flatMap { state.products[id: $0] }.map { ProductDetailFeature.State(product: $0) }
                return .none

            case .splitViewAppeared:
                state.autoSelectsFirst = true
                if state.detail == nil, let first = state.products.first {
                    state.detail = ProductDetailFeature.State(product: first)
                }
                return .none
            }
        }
        .forEach(\.path, action: \.path) { ProductDetailFeature() }
        .ifLet(\.$detail, action: \.detail) { ProductDetailFeature() }
    }
}
