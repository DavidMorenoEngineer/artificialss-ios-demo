import ComposableArchitecture
import Foundation

/// Sends a message to the lab. There is no backend in the demo: the mock
/// acknowledges the request and returns the confirmation to show. No network.
@DependencyClient
struct ContactClient: Sendable {
    var send: @Sendable (_ request: ContactRequest) async throws -> String
}

extension ContactClient {
    static func mock(latency: Duration = .zero) -> Self {
        Self(send: { request in
            try await Task.sleep(for: latency)
            return "Thanks, \(request.firstName) — the lab will reply to \(request.email) about \(request.productName)."
        })
    }
}

extension ContactClient: DependencyKey {
    static let liveValue: Self = .mock(latency: .milliseconds(600))
    static let previewValue: Self = .mock()
    static let testValue = Self()
}

extension DependencyValues {
    var contactClient: ContactClient {
        get { self[ContactClient.self] }
        set { self[ContactClient.self] = newValue }
    }
}
