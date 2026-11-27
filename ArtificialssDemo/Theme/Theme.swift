import SwiftUI
import UIKit

/// Design tokens from artificialss.ai's design system (the HSL variables in its
/// `globals.css`, light and dark): a warm cream canvas in light mode, a warm
/// charcoal in dark mode, forest-green primary, plum secondary and an orange accent
/// taken from the logo. Every token adapts to the system appearance.
enum AX {
    static let bg = adaptive(light: 0xF6EFEA, dark: 0x1D1916)
    static let bgDeep = adaptive(light: 0xEFE4DC, dark: 0x141110)
    static let surface = adaptive(light: 0xFFFFFF, dark: 0x2B2621)
    static let surfaceHigh = adaptive(light: 0xF0E7E0, dark: 0x3A322C)
    static let line = adaptive(light: 0xDBD0C7, dark: 0x3A322C)

    static let text = adaptive(light: 0x42352E, dark: 0xF8FAFC)
    static let textSoft = adaptive(light: 0x574A40, dark: 0xE2E0DD)
    static let muted = adaptive(light: 0x7D6A60, dark: 0xA1A1AA)
    static let dim = adaptive(light: 0x958075, dark: 0x7E7A78)

    static let primary = adaptive(light: 0x357E63, dark: 0x44A27F)
    static let primaryInk = adaptive(light: 0xFAFAFA, dark: 0xFAFAFA)
    static let secondary = adaptive(light: 0x82357C, dark: 0xC27DBB)
    static let accent = adaptive(light: 0xF85E12, dark: 0xF97939)
    static let teal = adaptive(light: 0x2C7A86, dark: 0x5FB3BF)
    static let sand = adaptive(light: 0x8A6A50, dark: 0xC9A88A)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1)
    }
}

/// The site sets headlines in Space Grotesk and body copy in Inter. The demo keeps to
/// the system faces — a bold, tightly tracked SF for display, SF for body — so every
/// style scales with Dynamic Type and nothing has to be bundled.
extension Font {
    static func axDisplay(_ style: TextStyle, weight: Weight = .bold) -> Font {
        .system(style, design: .default, weight: weight)
    }
    static func axBody(_ style: TextStyle = .subheadline, weight: Weight = .regular) -> Font {
        .system(style, design: .default, weight: weight)
    }
    static let axLabel = Font.system(.caption2, design: .monospaced, weight: .semibold)
}

extension View {
    /// Small uppercase tracked label ("PORTFOLIO").
    func axLabelStyle(_ color: Color = AX.primary) -> some View {
        font(.axLabel).tracking(1.4).textCase(.uppercase).foregroundStyle(color)
    }

    /// Tight tracking for display headings.
    func axDisplayTracking() -> some View { tracking(-0.4) }
}

extension EnvironmentValues {
    /// Set by the root view; lets leaf views pick roomier typography on iPad
    /// without each re-reading the size class.
    @Entry var isRegularWidth: Bool = false
}
