import SwiftUI

/// The Artificialss mark (the same vector logo as artificialss.ai).
struct LogoMark: View {
    var size: CGFloat = 28
    var body: some View {
        Image("Logo")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size, height: size)
            .accessibilityLabel("Artificialss")
    }
}

/// A product's monogram on an area-tinted tile — products have no photos in the demo.
struct MonogramTile: View {
    let product: Product
    var size: CGFloat = 60

    var body: some View {
        Text(product.monogram)
            .font(.system(size: size * (product.monogram.count > 2 ? 0.30 : 0.40), weight: .bold, design: .default))
            .tracking(-0.5)
            .foregroundStyle(product.accent)
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                    .fill(product.accent.opacity(0.14))
            )
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                    .strokeBorder(product.accent.opacity(0.55), lineWidth: size > 90 ? 2 : 1.2)
            )
            .accessibilityHidden(true)
    }
}

struct StatusBadge: View {
    let status: Status
    var body: some View {
        HStack(spacing: 5) {
            Circle().fill(status.color).frame(width: 6, height: 6)
            Text(status.rawValue).axLabelStyle(status.color)
        }
        .padding(.horizontal, 9).padding(.vertical, 5)
        .background(status.color.opacity(0.12), in: Capsule())
        .overlay(Capsule().strokeBorder(status.color.opacity(0.5), lineWidth: 1))
        .fixedSize()
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Status: \(status.rawValue)")
    }
}

struct TagChip: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.axBody(.caption))
            .foregroundStyle(AX.textSoft)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(AX.surfaceHigh, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.axBody(.headline, weight: .semibold))
            .foregroundStyle(AX.primaryInk)
            .frame(maxWidth: .infinity, minHeight: 24)
            .padding(.vertical, 13).padding(.horizontal, 18)
            .background(AX.primary, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.axBody(.headline, weight: .semibold))
            .foregroundStyle(AX.text)
            .frame(maxWidth: .infinity, minHeight: 24)
            .padding(.vertical, 13).padding(.horizontal, 18)
            .background(AX.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(AX.line, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.85 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

/// Wraps children onto new rows, like CSS flex-wrap. Used for stack and topic tags.
struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(width: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(width: bounds.width, subviews: subviews)
        for (index, origin) in result.origins.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y), proposal: .unspecified)
        }
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> (size: CGSize, origins: [CGPoint]) {
        var origins: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, maxX: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width {
                x = 0; y += rowHeight + spacing; rowHeight = 0
            }
            origins.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            maxX = max(maxX, x - spacing)
        }
        return (CGSize(width: maxX, height: y + rowHeight), origins)
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    var accent: Color = AX.primary
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).axLabelStyle(accent)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(AX.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(AX.line, lineWidth: 1))
    }
}

struct EmptyStateView: View {
    let symbol: String
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol).font(.largeTitle).foregroundStyle(AX.primary)
            Text(title).font(.axDisplay(.title2)).foregroundStyle(AX.text)
            Text(message).font(.axBody()).foregroundStyle(AX.muted).multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action).buttonStyle(.bordered).tint(AX.primary).padding(.top, 6)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}

/// Transient confirmation, shown at the bottom of the screen. The reducer owns
/// when it appears and disappears.
struct Toast: ViewModifier {
    let message: String?

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let message {
                Label(message, systemImage: "checkmark.circle.fill")
                    .font(.axBody(.footnote, weight: .medium))
                    .foregroundStyle(AX.text)
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .background(AX.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(AX.primary.opacity(0.6)))
                    .shadow(color: .black.opacity(0.12), radius: 12, y: 4)
                    .padding(.bottom, 150).padding(.horizontal, 20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .accessibilityIdentifier("toast")
            }
        }
        .animation(.snappy, value: message)
    }
}

extension View {
    func toast(_ message: String?) -> some View { modifier(Toast(message: message)) }
}

/// Search field used in the phone's top bar.
struct SearchField: View {
    @Binding var text: String
    let prompt: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").foregroundStyle(AX.dim)
            TextField("", text: $text, prompt: Text(prompt).foregroundStyle(AX.dim))
                .font(.axBody(.body))
                .foregroundStyle(AX.text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .accessibilityIdentifier("search.field")
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(AX.dim)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(AX.surface.opacity(0.85), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(AX.line))
    }
}
