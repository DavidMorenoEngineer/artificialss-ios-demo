import Foundation

/// What a visitor wants from the lab.
enum ContactTopic: String, CaseIterable, Hashable, Sendable {
    case demo = "Request a demo"
    case info = "Receive info"
    case project = "Start a project"
}

/// A validated message for the lab, built by `ContactFeature`.
struct ContactRequest: Equatable, Sendable {
    let productID: Product.ID
    let productName: String
    let topic: ContactTopic
    let name: String
    let email: String
    let organization: String?
    let message: String

    var firstName: String { String(name.split(separator: " ").first ?? "") }
}
