import SwiftUI

/// How domain values look. The domain types stay free of SwiftUI so they can be reused
/// (widgets, command-line tools, a server) without pulling in the UI framework.
extension Area {
    var color: Color {
        switch self {
        case .education: AX.accent
        case .conservation: AX.primary
        case .fintech: AX.secondary
        case .legal: AX.sand
        case .data: AX.teal
        case .language: AX.secondary
        }
    }

    var symbol: String {
        switch self {
        case .education: "graduationcap.fill"
        case .conservation: "leaf.fill"
        case .fintech: "chart.line.uptrend.xyaxis"
        case .legal: "building.columns.fill"
        case .data: "cylinder.split.1x2.fill"
        case .language: "text.quote"
        }
    }

    /// Stable, lowercase id for UI tests and launch arguments.
    var slug: String { rawValue.lowercased() }
}

extension Status {
    var color: Color {
        switch self {
        case .live, .available: AX.primary
        case .liveBeta, .openBeta: AX.teal
        case .alpha: AX.accent
        case .comingSoon: AX.secondary
        }
    }

    var slug: String { rawValue.lowercased().replacingOccurrences(of: " ", with: "-") }
}

extension Product {
    var accent: Color { area.color }
}
