import ComposableArchitecture
import SwiftUI

/// Product page. Adapts to the width it is given rather than the device:
/// a two-column layout when there is room (iPad detail pane), one column otherwise.
struct ProductDetailView: View {
    @Bindable var store: StoreOf<ProductDetailFeature>

    @Environment(\.isRegularWidth) private var isRegular
    private var product: Product { store.product }
    /// Measured width of the content area; decides one vs two columns.
    @State private var availableWidth: CGFloat = 0
    private let twoColumnMinWidth: CGFloat = 760

    var body: some View {
        ScrollView {
            Group {
                if availableWidth >= twoColumnMinWidth { twoColumn } else { oneColumn }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
            .frame(maxWidth: 1040)
            .frame(maxWidth: .infinity)
        }
        .background(AX.bg)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
        .safeAreaInset(edge: .bottom) { actionBar }
        .toast(store.toast)
        .navigationTitle(product.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { store.send(.expandTapped) } label: {
                    Label("Full screen", systemImage: "arrow.up.left.and.arrow.down.right")
                }
                .accessibilityIdentifier("detail.fullscreen")
            }
        }
        // While the full-screen view is up, it presents the contact sheet itself.
        .sheet(item: store.isImmersive ? .constant(nil) : $store.scope(state: \.contact, action: \.contact)) { contact in
            ContactView(store: contact)
        }
        .fullScreenCover(isPresented: $store.isImmersive) {
            ImmersiveProductView(store: store)
        }
    }

    // MARK: Layouts

    private var oneColumn: some View {
        VStack(spacing: 16) {
            hero
            about
            highlights
            stack
            EthicalAICard()
        }
    }

    private var twoColumn: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(spacing: 16) { hero; stack }
                .frame(width: 320)
            VStack(spacing: 16) { about; highlights; EthicalAICard() }
        }
    }

    // MARK: Sections

    private var hero: some View {
        VStack(spacing: 14) {
            MonogramTile(product: product, size: isRegular ? 120 : 100)
            VStack(spacing: 6) {
                Text(product.kicker).axLabelStyle(product.accent)
                Text(product.name)
                    .font(.axDisplay(isRegular ? .largeTitle : .title)).axDisplayTracking()
                    .foregroundStyle(AX.text).multilineTextAlignment(.center)
                Label(product.host, systemImage: "link").font(.axBody(.footnote)).foregroundStyle(AX.muted)
            }
            HStack(spacing: 8) {
                StatusBadge(status: product.status)
                Label(product.area.rawValue, systemImage: product.area.symbol)
                    .font(.axBody(.caption, weight: .semibold)).foregroundStyle(product.accent)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24).padding(.horizontal, 16)
        .background(
            LinearGradient(colors: [product.accent.opacity(0.16), AX.surface], startPoint: .top, endPoint: .bottom),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(AX.line))
        .accessibilityElement(children: .combine)
    }

    private var about: some View {
        SectionCard(title: "About", accent: product.accent) {
            Text(product.headline)
                .font(.axDisplay(isRegular ? .title2 : .title3)).axDisplayTracking()
                .foregroundStyle(AX.text)
                .fixedSize(horizontal: false, vertical: true)
            Text(product.description)
                .font(.axBody(.body)).foregroundStyle(AX.textSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var highlights: some View {
        SectionCard(title: "What it does") {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(product.highlights, id: \.self) { item in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(AX.primary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title).font(.axBody(.subheadline, weight: .semibold)).foregroundStyle(AX.text)
                            if let detail = item.detail {
                                Text(detail).font(.axBody(.footnote)).foregroundStyle(AX.muted)
                            }
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var stack: some View {
        SectionCard(title: "Stack") {
            FlowLayout(spacing: 8) { ForEach(product.stack, id: \.self) { TagChip(text: $0) } }
            if !product.tags.isEmpty {
                Text("Topics").axLabelStyle(AX.muted).padding(.top, 4)
                FlowLayout(spacing: 8) { ForEach(product.tags, id: \.self) { TagChip(text: $0) } }
            }
        }
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            Button { store.send(.viewProjectTapped) } label: {
                Label("View project", systemImage: "arrow.up.right")
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityIdentifier("detail.viewProject")
            Button("Request a demo") { store.send(.contactTapped) }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("detail.contact")
        }
        .frame(maxWidth: 560)
        .padding(.horizontal, 20).padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial.opacity(0.9))
        .background(AX.bg.opacity(0.6))
    }
}

/// The lab's published commitments (home page, "Ethical AI Labs"), shown on every product.
struct EthicalAICard: View {
    var body: some View {
        SectionCard(title: "Ethical AI commitments", accent: AX.secondary) {
            Text("Every initiative is evaluated against technical merit, measurable social benefit, and a transparent ecological footprint.")
                .font(.axBody(.footnote)).foregroundStyle(AX.muted)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Commitment.ethicalAI, id: \.self) { item in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: item.symbol)
                            .font(.footnote)
                            .frame(width: 32, height: 32)
                            .foregroundStyle(AX.primary)
                            .background(AX.primary.opacity(0.12), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title).font(.axBody(.subheadline, weight: .semibold)).foregroundStyle(AX.text)
                            Text(item.detail).font(.axBody(.footnote)).foregroundStyle(AX.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .accessibilityIdentifier("detail.ethics")
    }
}

/// Full-screen, editorial presentation of a product — the website's big-headline
/// section treatment, for showing a product off on a large display.
struct ImmersiveProductView: View {
    @Bindable var store: StoreOf<ProductDetailFeature>

    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var hSize
    private var product: Product { store.product }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            background
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    HStack(spacing: 16) {
                        MonogramTile(product: product, size: 64)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(product.name).font(.axDisplay(.title)).axDisplayTracking().foregroundStyle(AX.text)
                            Text(product.kicker).axLabelStyle(product.accent)
                        }
                    }
                    Text(product.headline)
                        .font(.system(size: hSize == .regular ? 54 : 34, weight: .bold))
                        .tracking(-1)
                        .foregroundStyle(AX.text)
                        .lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(product.summary).font(.axBody(.title3)).foregroundStyle(AX.textSoft)
                        .fixedSize(horizontal: false, vertical: true)
                    FlowLayout(spacing: 8) {
                        StatusBadge(status: product.status)
                        ForEach(product.stack, id: \.self) { TagChip(text: $0) }
                    }
                    HStack(spacing: 12) {
                        Button { store.send(.viewProjectTapped) } label: {
                            Label("View project", systemImage: "arrow.up.right")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        Button("Request a demo") { store.send(.contactTapped) }
                            .buttonStyle(SecondaryButtonStyle())
                            .accessibilityIdentifier("immersive.contact")
                    }
                    .frame(maxWidth: 480)
                }
                .padding(.horizontal, hSize == .regular ? 72 : 24)
                .padding(.vertical, 72)
                .frame(maxWidth: 900, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.headline).foregroundStyle(AX.text)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .padding(16)
            .accessibilityLabel("Close")
            .accessibilityIdentifier("immersive.close")
        }
        .toast(store.toast)
        .sheet(item: $store.scope(state: \.contact, action: \.contact)) { contact in
            ContactView(store: contact)
        }
    }

    private var background: some View {
        ZStack {
            AX.bgDeep
            RadialGradient(colors: [product.accent.opacity(0.28), .clear], center: .topLeading, startRadius: 20, endRadius: 700)
            Text(product.monogram)
                .font(.system(size: hSize == .regular ? 420 : 200, weight: .heavy))
                .tracking(-8)
                .foregroundStyle(product.accent.opacity(0.07))
                .offset(x: hSize == .regular ? 120 : 40, y: hSize == .regular ? 200 : 260)
        }
        .ignoresSafeArea()
    }
}
