import ComposableArchitecture
import Foundation

@Reducer
struct ProductDetailFeature {
    @ObservableState
    struct State: Equatable, Identifiable {
        let product: Product
        var isImmersive = false
        var toast: String?
        @Presents var contact: ContactFeature.State?
        var id: Product.ID { product.id }
    }

    enum Action: BindableAction {
        case binding(BindingAction<State>)
        case expandTapped
        case viewProjectTapped
        case contactTapped
        case contact(PresentationAction<ContactFeature.Action>)
        case toastDismissed
    }

    private enum CancelID { case toast }

    @Dependency(\.openURL) var openURL
    @Dependency(\.continuousClock) var clock

    var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .binding:
                return .none

            case .expandTapped:
                state.isImmersive = true
                return .none

            case .viewProjectTapped:
                let url = state.product.url
                return .run { _ in await openURL(url) }

            case .contactTapped:
                state.contact = ContactFeature.State(product: state.product)
                return .none

            case .contact(.presented(.delegate(.sent(let message)))):
                state.contact = nil
                state.toast = message
                return .run { send in
                    try await clock.sleep(for: .seconds(3))
                    await send(.toastDismissed)
                }
                .cancellable(id: CancelID.toast, cancelInFlight: true)

            case .contact(.presented(.delegate(.cancelled))):
                state.contact = nil
                return .none

            case .contact:
                return .none

            case .toastDismissed:
                state.toast = nil
                return .none
            }
        }
        .ifLet(\.$contact, action: \.contact) { ContactFeature() }
    }
}
