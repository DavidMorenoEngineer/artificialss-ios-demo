import ComposableArchitecture
import Foundation

/// Fetches the portfolio. All demo content lives here, behind the client, so the
/// reducers never know whether data is local or remote: swap `liveValue` for a
/// URLSession-backed implementation and nothing else changes.
@DependencyClient
struct PortfolioClient: Sendable {
    var fetchAll: @Sendable () async throws -> [Product]
}

extension PortfolioClient {
    /// Serves the catalog after an optional simulated network delay.
    static func mock(latency: Duration = .zero) -> Self {
        Self(fetchAll: {
            try await Task.sleep(for: latency)
            return mockProducts
        })
    }

    /// The products on artificialss.ai/portfolio, in the home page's order. Copy, stacks,
    /// tags and status are taken from the public site.
    static let mockProducts: [Product] = [
        Product(
            id: "lettras", name: "Lettras.org", monogram: "Lt", kicker: "Education · Free",
            headline: "Lettras — puzzles that respect every letter.",
            summary: "Free word-search maker and Unicode text styles in six languages that keep every native letter and accent — Ñ, Ç, ẞ. Print a PDF, PNG or SVG with the answer page: a free resource for teachers.",
            description: "Lettras is a free puzzle site and developer toolkit in six languages: Spanish, English, Portuguese, French, German and Italian. Every puzzle keeps the native letters of its language — Ñ, Ç, ẞ and every accent — one letter per cell. Teachers, authors and families make a word search in seconds, and developers get the same engine as an npm library, a Kotlin library and an MCP server.",
            highlights: [
                Highlight(title: "Word-search generator", detail: "Use your own words or topics from a dictionary of more than two million words. Print a PDF (A4 or Letter), PNG or SVG with the answer page and no watermark."),
                Highlight(title: "Social Media Styles", detail: "22 standard Unicode text styles for Instagram, TikTok, WhatsApp and more that keep accents."),
                Highlight(title: "Free for teachers", detail: "Vocabulary sheets for any subject and language, ready to print for the classroom. No sign-up and no watermark."),
                Highlight(title: "Safe by design", detail: "A blocklist of about 30,000 unwanted words is checked in every direction of every grid by the Rust engine."),
                Highlight(title: "Free developer SDK", detail: "npm, Kotlin and an MCP server that run locally with no keys."),
            ],
            stack: ["Next.js", "React", "TypeScript", "Tailwind", "Rust", "WebAssembly", "Supabase", "Vercel"],
            tags: ["Education", "Free"],
            area: .education, status: .live, url: URL(string: "https://www.lettras.org/")!),
        Product(
            id: "papasar", name: "Papasar.cr", monogram: "Pa", kicker: "Higher Education",
            headline: "Free Standardized Test and university-admission preparation for Costa Rican students.",
            summary: "Practice platform for Costa Rican students preparing for public university entrance exams and final grades — play with friends.",
            description: "Papasar.cr aligns directly with the Costa Rican curriculum — the MEP Standardized Tests (9° and 11°) and the admissions tests for Costa Rica's five public universities: UCR, TEC, UNA, UTN, and UNED. Now live: a directory of 270+ university careers, a full profile for each university, and five-year historical cutoff-score comparisons. Free for every student. Available on iOS, Android, and the web.",
            highlights: [
                Highlight(title: "Pruebas Estandarizadas and university admissions", detail: "Practice modules covering the 9° and 11° Standardized Tests, and the admissions tests of UCR, TEC, UNA and UTN."),
                Highlight(title: "Careers & university directory", detail: "270+ university careers across UCR, TEC, UNA, UTN, and UNED — each with degree plan, historical cutoff score, campus locations, and official links."),
                Highlight(title: "Historical cutoff scores", detail: "A five-year comparison of cutoff scores for every career at UCR, UNA, and TEC."),
                Highlight(title: "Admission calculator", detail: "Your estimated nota de admisión for UCR, UNA, and TEC using each university's real published weighting formula."),
            ],
            stack: ["KMM", "Android", "iOS", "Web", "Next.js", "Supabase", "Compose Multiplatform", "Firebase", "Vercel"],
            tags: ["Higher Education", "Multiplayer", "Gamification"],
            area: .education, status: .openBeta, url: URL(string: "https://papasar.cr")!),
        Product(
            id: "antiquantum", name: "Antiquantum.eco", monogram: "Aq", kicker: "Conservation Platform",
            headline: "Post-quantum cryptography and AI-powered field hardware for ecological data.",
            summary: "Post-quantum cryptographic platform — entropy generation, hashing, and ESG services funding conservation in Turrialba, Costa Rica.",
            description: "An audit-grade platform for ecological land registries, pollinator monitoring, and corporate ESG records. Antiquantum combines banking-class post-quantum cryptography with on-site cameras and sensor hardware running AI inference at the edge — producing field data that is signed, verifiable, and tamper-evident from the moment of capture.",
            highlights: [
                Highlight(title: "AI-powered cameras and field hardware for in-situ ecological data"),
                Highlight(title: "Banking-class post-quantum signing on every record"),
                Highlight(title: "Secure oracles bridging field sensors to on-chain registries"),
                Highlight(title: "Public, real-time token usage and corporate audit dashboard"),
            ],
            stack: ["Astro", "Panda CSS", "Firebase", "SHA-512", "cPanel"],
            tags: ["Post-Quantum", "Cryptography", "ESG", ".eco", "EN/ES/FR/DE", "Eco-Security", "Conservation"],
            area: .conservation, status: .alpha, url: URL(string: "https://antiquantum.eco")!),
        Product(
            id: "cryptoally", name: "CryptoAlly.dev", monogram: "CA", kicker: "Fintech",
            headline: "Live, free portfolio tracking for cryptocurrency and equities.",
            summary: "Live, free wallet, cryptocurrency and equity tracker. Multi-chain support, real-time markets, smart alerts. Currently in alpha.",
            description: "CryptoAlly is a public, real-time wallet, cryptocurrency, and equity tracker, built native on Android and iOS with Kotlin Multiplatform, and on the web with Rust and Dioxus, server-rendered so every asset page can be found by search engines. It's backed by the official CryptoAlly API — a public REST API built in Rust, open-sourced under MIT — serving historical price and catalog data for 1,864 assets. Always free to use.",
            highlights: [
                Highlight(title: "Wallet tracking across 21 blockchains"),
                Highlight(title: "1,864 assets covered — crypto, stablecoins, US stocks/ETFs, commodities, and 27 international stock markets"),
                Highlight(title: "Whale and insider wallet tracing with smart alerts"),
                Highlight(title: "Live spot commodities — gold, silver, platinum, palladium"),
                Highlight(title: "22 live fiat currency rates"),
                Highlight(title: "Powered by the official, open-source CryptoAlly API — built in Rust, MIT-licensed"),
            ],
            stack: ["Kotlin", "Compose Multiplatform", "KMM", "Rust", "Dioxus", "Supabase", "Firebase", "Vercel"],
            tags: ["Android", "iOS", "Web", "Fintech", "Crypto", "SEO", "Multi-chain", "AI Predictions"],
            area: .fintech, status: .alpha, url: URL(string: "https://www.cryptoally.dev")!),
        Product(
            id: "leyreal", name: "Leyreal.com", monogram: "LR", kicker: "Legal Tech",
            headline: "Free AI legal review and document scanning under Costa Rican law.",
            summary: "Free, open-access Costa Rican law platform: browse the public law database, look up norms in plain language and scan documents with AI. Live beta.",
            description: "Leyreal.com is our free, open-access legal companion for Costa Rica, now in live beta. Look up laws in plain language, browse the public law database, build on the official LeyReal API (leyreal.dev), and scan contracts and documents so AI can flag risky clauses.",
            highlights: [
                Highlight(title: "Document scanning", detail: "Upload a contract or legal document and AI reviews every clause against Costa Rican law, flagging risks and abusive terms."),
                Highlight(title: "Plain-language legal lookup", detail: "Search laws, procedures, and requirements explained in everyday Spanish and English."),
                Highlight(title: "Free public law database & registry", detail: "An open, continuously updated registry of Costa Rican legislation, decrees, and jurisprudence."),
            ],
            stack: ["Next.js", "React", "TypeScript", "Tailwind", "Neon Postgres", "Upstash", "Vercel", "PDF.js", "OCR"],
            tags: ["AI", "Legal Tech"],
            area: .legal, status: .liveBeta, url: URL(string: "https://www.leyreal.com/")!),
        Product(
            id: "leyreal-api", name: "LeyReal API", monogram: "API", kicker: "Legal Tech · Developers",
            headline: "Structured legal data for developers and researchers.",
            summary: "The official LeyReal API: structured Costa Rican legislation — full text, relations and classification — as REST/JSON, in English, Spanish and Portuguese. Built in Rust. Live beta.",
            description: "The official LeyReal API (leyreal.dev) serves structured Costa Rican legal data in English, Spanish and Portuguese, built for developers and researchers. An MIT-licensed public showcase of its architecture is on GitHub.",
            highlights: [
                Highlight(title: "Multilingual API (English, Spanish & Portuguese)"),
                Highlight(title: "Full text, relations and classification as REST/JSON"),
                Highlight(title: "HKDF + Feistel opaque IDs"),
                Highlight(title: "MIT showcase on GitHub"),
            ],
            stack: ["Rust", "REST / JSON", "Vercel Rust runtime", "Neon Postgres"],
            tags: ["REST API", "Opaque IDs", "Multilingual"],
            area: .legal, status: .liveBeta, url: URL(string: "https://www.leyreal.dev/")!),
        Product(
            id: "marca", name: "Marca.eco", monogram: "Ma", kicker: "Conservation Platform",
            headline: "Open registry for protected ecological land.",
            summary: "Eco certification platform — public registry, profiles, certificates, land records, and donor registry, with a Compose Multiplatform dashboard.",
            description: "Marca.eco is the platform's public-facing surface — a transparent registry of ecological parcels and binding conservation commitments. Any user can verify a parcel's protected status and the records backing it, with no account required.",
            highlights: [
                Highlight(title: "Open, public land registry"),
                Highlight(title: "Binding, auditable conservation commitments"),
                Highlight(title: "Pollinator and biodiversity network records"),
                Highlight(title: "No account required for verification"),
            ],
            stack: ["Astro", "Panda CSS", "Firebase", "Supabase"],
            tags: [".eco", "Conservation", "Cryptography"],
            area: .conservation, status: .comingSoon, url: URL(string: "https://profiles.eco/marca")!),
        Product(
            id: "data-engineering", name: "Data Engineering & Automated Data Sourcing", monogram: "DE", kicker: "Data Engineering",
            headline: "Reverse-engineering and structuring public data at scale.",
            summary: "We build automated pipelines that source, structure, clean, and continuously audit data from any system — including ones with no API, such as public web and government portals — to power our AI products' grounded, citable answers.",
            description: "Behind Papasar's university directory and Leyreal's legal corpus is the same discipline: turning scattered, undocumented public sources into clean, structured, continuously verified datasets — without touching anyone's private data.",
            highlights: [
                Highlight(title: "Reverse-engineering legacy systems", detail: "Mapping the structure of undocumented government and institutional systems so their public data can be accessed reliably and at scale."),
                Highlight(title: "Checkpointed relation-graph crawling", detail: "Traversing linked records as a graph, with resumable checkpoints, to collect tens of thousands of documents without gaps or duplicates."),
                Highlight(title: "Continuous data auditing", detail: "A standing rigor register that tracks defects and drift, so datasets stay accurate as source systems change."),
                Highlight(title: "Structured, queryable datasets", detail: "Raw public records transformed into normalized, queryable datasets ready to power search, comparison, and AI features."),
            ],
            stack: ["Python", "ETL", "Web Crawling"],
            tags: ["Data Engineering", "Data Curation"],
            area: .data, status: .available, url: URL(string: "https://artificialss.ai/portfolio#data-engineering")!),
        Product(
            id: "linguistic-audit", name: "Linguistic Audit", monogram: "LA", kicker: "Style & Standards",
            headline: "Style, standards, and document modernization for companies and institutions.",
            summary: "Three turnkey workflows for companies and institutions: custom style & standards manuals, bulk document migration to new standards, and an inclusive-language MCP integration for Claude and Gemini.",
            description: "Three turnkey workflows for organizations migrating documentation to new style and compliance standards — APA, ISO, brand voice, inclusive language, and more — fast and AI-assisted, ready to deploy across documentation, internal training, and AI-assisted writing. Every workflow is delivered with parallel English and Spanish documentation when needed.",
            highlights: [
                Highlight(title: "Inclusive-language manuals for companies", detail: "Available — a custom institutional manual covering tone, terminology, examples, and edge cases, with an adoption guide and a quick-reference card."),
                Highlight(title: "Document migration to new standards", detail: "Available — bulk rewrite to APA, ISO, inclusive language or your style guide, with a change report per file and attorney review for legal copy."),
                Highlight(title: "Inclusive-language MCP (Claude / Gemini)", detail: "In development — applies your organization's manual automatically to drafts, emails, contracts, and product copy."),
            ],
            stack: ["MCP", "Claude", "Gemini"],
            tags: ["Style Manuals", "Document Migration", "Inclusive Language"],
            area: .language, status: .available, url: URL(string: "https://artificialss.ai/portfolio")!),
    ]
}

extension PortfolioClient: DependencyKey {
    // No backend in the demo: "live" is the mock with a realistic delay.
    static let liveValue: Self = .mock(latency: .milliseconds(450))
    static let previewValue: Self = .mock()
    // Unimplemented: a test that reaches this client without overriding it fails, so each
    // test states exactly what the feature touches.
    static let testValue = Self()
}

extension DependencyValues {
    var portfolioClient: PortfolioClient {
        get { self[PortfolioClient.self] }
        set { self[PortfolioClient.self] = newValue }
    }
}
