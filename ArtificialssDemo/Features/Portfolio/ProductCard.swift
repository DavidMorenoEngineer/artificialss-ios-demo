import SwiftUI

/// Phone list card: monogram, name, status, the home-page summary and the first tags.
struct ProductCard: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                MonogramTile(product: product, size: 56)
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.kicker).axLabelStyle(product.accent).lineLimit(1).minimumScaleFactor(0.75)
                    Text(product.name).font(.axDisplay(.title3)).axDisplayTracking().foregroundStyle(AX.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                StatusBadge(status: product.status)
            }
            Text(product.summary)
                .font(.axBody(.subheadline))
                .foregroundStyle(AX.textSoft)
                .lineLimit(3)
            HStack {
                FlowLayout { ForEach(product.stack.prefix(3), id: \.self) { TagChip(text: $0) } }
                Spacer(minLength: 8)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(AX.dim)
            }
        }
        .padding(18)
        .background(AX.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(AX.line, lineWidth: 1))
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Sidebar row used in the iPad split view: a compact card with a stack preview,
/// an area-tinted background and a green outline when selected.
struct ProductRow: View {
    let product: Product
    var isSelected = false

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            MonogramTile(product: product, size: 52)
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline) {
                    Text(product.name).font(.axDisplay(.headline)).foregroundStyle(AX.text).lineLimit(2)
                    Spacer(minLength: 6)
                    StatusBadge(status: product.status)
                }
                Text(product.kicker).axLabelStyle(product.accent)
                HStack(spacing: 6) {
                    ForEach(product.stack.prefix(3), id: \.self) { tag in
                        Text(tag)
                            .font(.axBody(.caption2))
                            .foregroundStyle(AX.textSoft)
                            .lineLimit(1)
                            .padding(.horizontal, 8).padding(.vertical, 3)
                            .background(AX.surfaceHigh, in: Capsule())
                    }
                }
                .padding(.top, 2)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(LinearGradient(
                    colors: [product.accent.opacity(isSelected ? 0.16 : 0.05), AX.surface],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(isSelected ? AX.primary : AX.line, lineWidth: isSelected ? 1.5 : 1)
        )
        .shadow(color: isSelected ? AX.primary.opacity(0.15) : .clear, radius: 12, y: 4)
        .animation(.snappy(duration: 0.2), value: isSelected)
        .accessibilityElement(children: .combine)
    }
}

/// Area chips (Education · Conservation · Fintech · …) and, below, status chips.
struct FilterChips: View {
    @Binding var area: Area?
    @Binding var status: Status?
    var statuses: [Status] = Status.allCases

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            row {
                chip("All", symbol: nil, color: AX.primary, isOn: area == nil, id: "area.all") { area = nil }
                ForEach(Area.allCases, id: \.self) { item in
                    chip(item.rawValue, symbol: item.symbol, color: item.color, isOn: area == item, id: "area.\(item.slug)") {
                        area = area == item ? nil : item
                    }
                }
            }
            row {
                ForEach(statuses, id: \.self) { item in
                    statusChip(item)
                }
            }
        }
    }

    private func row<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) { content() }.padding(.horizontal, 20)
        }
        .scrollClipDisabled()
    }

    private func chip(_ title: String, symbol: String?, color: Color, isOn: Bool, id: String,
                      action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(.snappy) { action() }
        } label: {
            HStack(spacing: 6) {
                if let symbol { Image(systemName: symbol).font(.caption).foregroundStyle(isOn ? AX.primaryInk : color) }
                Text(title).font(.axBody(.subheadline, weight: .medium))
            }
            .foregroundStyle(isOn ? AX.primaryInk : AX.textSoft)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(isOn ? AX.primary : AX.surface, in: Capsule())
            .overlay(Capsule().strokeBorder(isOn ? AX.primary : AX.line))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityIdentifier(id)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func statusChip(_ item: Status) -> some View {
        let isOn = status == item
        return Button {
            withAnimation(.snappy) { status = isOn ? nil : item }
        } label: {
            HStack(spacing: 5) {
                Circle().fill(isOn ? AX.primaryInk : item.color).frame(width: 6, height: 6)
                Text(item.rawValue).font(.axBody(.caption, weight: .semibold))
            }
            .foregroundStyle(isOn ? AX.primaryInk : AX.muted)
            .padding(.horizontal, 11).padding(.vertical, 6)
            .background(isOn ? item.color : .clear, in: Capsule())
            .overlay(Capsule().strokeBorder(isOn ? item.color : AX.line))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Status \(item.rawValue)")
        .accessibilityIdentifier("status.\(item.slug)")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
