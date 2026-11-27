import ComposableArchitecture
import Foundation

/// "Request a demo / Contact the lab": a small form with validation. On success it tells
/// its parent through a delegate action; the parent closes the sheet and shows the toast.
@Reducer
struct ContactFeature {
    @ObservableState
    struct State: Equatable {
        enum Field: Hashable, CaseIterable { case name, email, organization, message }

        let productID: Product.ID
        let productName: String
        var topic: ContactTopic = .demo
        var name = ""
        var email = ""
        var organization = ""
        var message = ""
        /// Errors are shown only after the first submit attempt, then live as the user types.
        var showsErrors = false
        var isSending = false
        var sendError: String?

        init(product: Product, topic: ContactTopic = .demo) {
            productID = product.id
            productName = product.name
            self.topic = topic
        }

        var errors: [Field: String] {
            var errors: [Field: String] = [:]
            if name.trimmed.isEmpty { errors[.name] = "Tell us your name." }
            if email.trimmed.isEmpty {
                errors[.email] = "Add an email so the lab can reply."
            } else if !Self.isValidEmail(email.trimmed) {
                errors[.email] = "That email doesn’t look right."
            }
            if message.trimmed.count < 10 { errors[.message] = "Write at least 10 characters." }
            return errors
        }

        var isValid: Bool { errors.isEmpty }

        func error(for field: Field) -> String? { showsErrors ? errors[field] : nil }

        var request: ContactRequest {
            ContactRequest(
                productID: productID, productName: productName, topic: topic,
                name: name.trimmed, email: email.trimmed,
                organization: organization.trimmed.isEmpty ? nil : organization.trimmed,
                message: message.trimmed)
        }

        static func isValidEmail(_ value: String) -> Bool {
            value.wholeMatch(of: /[^@\s]+@[^@\s]+\.[^@\s]{2,}/) != nil
        }
    }

    enum Action: BindableAction {
        case binding(BindingAction<State>)
        case submitTapped
        case sendResponse(Result<String, any Error>)
        case cancelTapped
        case delegate(Delegate)

        @CasePathable
        enum Delegate: Equatable {
            case sent(String)
            case cancelled
        }
    }

    @Dependency(\.contactClient) var contactClient

    var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .binding:
                state.sendError = nil
                return .none

            case .submitTapped:
                state.showsErrors = true
                guard state.isValid, !state.isSending else { return .none }
                state.isSending = true
                state.sendError = nil
                let request = state.request
                return .run { send in
                    do {
                        await send(.sendResponse(.success(try await contactClient.send(request))))
                    } catch {
                        await send(.sendResponse(.failure(error)))
                    }
                }

            case .sendResponse(.success(let message)):
                state.isSending = false
                return .send(.delegate(.sent(message)))

            case .sendResponse(.failure):
                state.isSending = false
                state.sendError = "Couldn’t send your request. Please try again."
                return .none

            case .cancelTapped:
                return .send(.delegate(.cancelled))

            case .delegate:
                return .none
            }
        }
    }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
