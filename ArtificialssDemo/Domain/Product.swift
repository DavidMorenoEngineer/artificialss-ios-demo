import Foundation

/// The area of work a product belongs to — the portfolio's main filter.
enum Area: String, CaseIterable, Hashable, Sendable {
    case education = "Education"
    case conservation = "Conservation"
    case fintech = "Fintech"
    case legal = "Legal"
    case data = "Data"
    case language = "Language"
}

/// Release status, as the site labels it.
enum Status: String, CaseIterable, Hashable, Sendable {
    case live = "Live"
    case liveBeta = "Live Beta"
    case openBeta = "Open Beta"
    case alpha = "Alpha"
    case comingSoon = "Coming Soon"
    case available = "Available"
}

/// One feature of a product, as listed on its portfolio section.
struct Highlight: Hashable, Sendable {
    let title: String
    var detail: String?
}

/// A product of the laboratory, with the copy from artificialss.ai.
struct Product: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    /// Two or three letters for the monogram tile.
    let monogram: String
    /// Small label above the name ("Legal Tech", "Conservation Platform").
    let kicker: String
    /// The section headline on the portfolio page.
    let headline: String
    /// The short card copy from the home page.
    let summary: String
    /// The long description from the portfolio page.
    let description: String
    let highlights: [Highlight]
    /// The technology stack.
    let stack: [String]
    /// Topic tags shown on the home page card.
    let tags: [String]
    let area: Area
    let status: Status
    let url: URL

    var host: String { url.host(percentEncoded: false).map { $0.replacingOccurrences(of: "www.", with: "") } ?? url.absoluteString }

    func matches(_ query: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return true }
        return ([name, kicker, headline, summary, description, area.rawValue] + tags + stack + highlights.map(\.title))
            .contains { $0.localizedCaseInsensitiveContains(q) }
    }
}

/// One of the published constraints the lab holds itself to (home page, "Ethical AI Labs").
struct Commitment: Hashable, Sendable {
    let title: String
    let detail: String
    let symbol: String

    static let ethicalAI: [Commitment] = [
        Commitment(
            title: "Social Impact First",
            detail: "Our entire product portfolio is built with environmental responsibility and social impact in mind — every release is designed to help the people, communities, and ecosystems it serves.",
            symbol: "person.3.fill"),
        Commitment(
            title: "Ecological Footprint",
            detail: "Model selection, caching, and infrastructure decisions are made with energy cost as a first-class input. We prefer Costa Rican hydro-grid hosting and report compute consumption transparently.",
            symbol: "leaf.fill"),
        Commitment(
            title: "Transparent Agents",
            detail: "In every public-facing agent — legal review, ecological audit, education — we publish the actions taken, the model used, and the human review applied. No opaque automation reaches end users.",
            symbol: "eye.fill"),
        Commitment(
            title: "Open AI Curriculum",
            detail: "Our Academy publishes a complete ethical-AI education path — from introductory workshops to advanced programs on edge AI and agentic systems — kept free or open-source for educators, students, and community projects.",
            symbol: "graduationcap.fill"),
    ]
}
