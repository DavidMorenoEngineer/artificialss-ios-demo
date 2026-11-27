import ComposableArchitecture
import SwiftUI

/// Picks the navigation model from the horizontal size class, so the same code
/// handles iPhone, iPad, iPad split-screen and Slide Over.
struct PortfolioView: View {
    @Bindable var store: StoreOf<PortfolioFeature>
    @Environment(\.horizontalSizeClass) private var hSize

    var body: some View {
        Group {
            if hSize == .regular {
                PortfolioSplitView(store: store)
            } else {
                PortfolioStackView(store: store)
            }
        }
        .environment(\.isRegularWidth, hSize == .regular)
        .tint(AX.primary)
        .task { await store.send(.task).finish() }
    }
}

private enum Copy {
    static let label = "Portfolio"
    static let title = "The applications we build, and the reasons we build them."
    static let intro = "Each one targets a real problem we have encountered up close. Tap a product for its story, stack and status."
    static let searchPrompt = "Search products, tech or topics"
    static let footnote = "Products, copy and status from artificialss.ai. The demo has no backend: the contact form is mocked."
}

// MARK: - iPhone

private struct PortfolioStackView: View {
    @Bindable var store: StoreOf<PortfolioFeature>

    var body: some View {
        NavigationStack(path: $store.scope(state: \.path, action: \.path)) {
            ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 14) {
                    header
                    FilterChips(area: $store.areaFilter, status: $store.statusFilter, statuses: store.availableStatuses)
                        .padding(.horizontal, -20)
                    content
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
                .frame(maxWidth: 680)
                .frame(maxWidth: .infinity)
            }
            .demoScroll(proxy: proxy, isLoaded: store.phase == .loaded)
            .background(AX.bg)
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .top, spacing: 0) { topBar }
            }
        } destination: { detailStore in
            ProductDetailView(store: detailStore)
        }
    }

    /// Logo, title and search, on a slightly translucent band. Cards scroll underneath it.
    private var topBar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                LogoMark(size: 26)
                Text("Artificialss").font(.axDisplay(.headline)).axDisplayTracking().foregroundStyle(AX.text)
            }
            SearchField(text: $store.query, prompt: Copy.searchPrompt)
        }
        .padding(.horizontal, 16).padding(.top, 4).padding(.bottom, 10)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                Rectangle().fill(.ultraThinMaterial)
                Rectangle().fill(AX.bg.opacity(0.6))
            }
            .overlay(alignment: .bottom) { Rectangle().fill(AX.line).frame(height: 0.5) }
            .ignoresSafeArea(edges: .top)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Copy.label).axLabelStyle()
            Text(Copy.title)
                .font(.axDisplay(.largeTitle)).axDisplayTracking().foregroundStyle(AX.text)
                .fixedSize(horizontal: false, vertical: true)
            Text(Copy.intro).font(.axBody()).foregroundStyle(AX.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8).padding(.bottom, 4)
    }

    @ViewBuilder private var content: some View {
        switch store.phase {
        case .loading:
            ForEach(0..<3, id: \.self) { _ in SkeletonCard() }
        case .failed(let message):
            EmptyStateView(symbol: "wifi.exclamationmark", title: "Something went wrong", message: message,
                           actionTitle: "Try again") { store.send(.retryTapped) }
        case .loaded:
            if store.results.isEmpty {
                EmptyStateView(symbol: "magnifyingglass", title: "No products match",
                               message: "Try another term or clear the filters.",
                               actionTitle: "Clear filters") { store.send(.clearFiltersTapped, animation: .default) }
            } else {
                ForEach(store.results) { product in
                    NavigationLink(state: ProductDetailFeature.State(product: product)) { ProductCard(product: product) }
                        .buttonStyle(.plain)
                        .id(product.id)
                        .accessibilityIdentifier("product.\(product.id)")
                }
                Text(Copy.footnote)
                    .font(.axBody(.caption)).foregroundStyle(AX.dim).padding(.top, 8)
            }
        }
    }
}

// MARK: - iPad

private struct PortfolioSplitView: View {
    @Bindable var store: StoreOf<PortfolioFeature>
    @State private var visibility: NavigationSplitViewVisibility = .all

    var body: some View {
        NavigationSplitView(columnVisibility: $visibility) {
            sidebar
                .navigationTitle("Portfolio")
                .navigationSplitViewColumnWidth(min: 400, ideal: 430, max: 470)
        } detail: {
            NavigationStack {
                if let detail = store.scope(state: \.detail, action: \.detail.presented) {
                    ProductDetailView(store: detail).id(detail.product.id)
                } else {
                    EmptyStateView(symbol: "square.grid.2x2", title: "Pick a product",
                                   message: "Choose a product from the list to see its details.")
                        .frame(maxWidth: .infinity, maxHeight: .infinity).background(AX.bg)
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .onAppear { store.send(.splitViewAppeared) }
    }

    /// The list's selection is the open product; picking a row is an action.
    private var selection: Binding<Product.ID?> {
        Binding(get: { store.detail?.id }, set: { store.send(.productSelected($0)) })
    }

    private var sidebar: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    LogoMark(size: 22)
                    Text("Artificialss").axLabelStyle(AX.text)
                }
                Text(Copy.title)
                    .font(.axDisplay(.title2)).axDisplayTracking().foregroundStyle(AX.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 12)

            FilterChips(area: $store.areaFilter, status: $store.statusFilter, statuses: store.availableStatuses)
                .padding(.bottom, 8)

            switch store.phase {
            case .loading:
                ProgressView().tint(AX.primary).frame(maxWidth: .infinity, maxHeight: .infinity)
            case .failed(let message):
                EmptyStateView(symbol: "wifi.exclamationmark", title: "Something went wrong", message: message,
                               actionTitle: "Try again") { store.send(.retryTapped) }
                Spacer()
            case .loaded:
                if store.results.isEmpty {
                    EmptyStateView(symbol: "magnifyingglass", title: "No products match",
                                   message: "Try another term or clear the filters.",
                                   actionTitle: "Clear filters") { store.send(.clearFiltersTapped, animation: .default) }
                    Spacer()
                } else {
                    List(store.results, selection: selection) { product in
                        ProductRow(product: product, isSelected: store.detail?.id == product.id)
                            .tag(product.id)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            .accessibilityIdentifier("product.\(product.id)")
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
        }
        .background(AX.bg)
        .searchable(text: $store.query, placement: .navigationBarDrawer(displayMode: .always), prompt: Copy.searchPrompt)
    }
}

private struct SkeletonCard: View {
    @State private var pulse = false
    var body: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(AX.surface)
            .frame(height: 170)
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(AX.line))
            .opacity(pulse ? 0.45 : 1)
            .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: pulse)
            .onAppear { pulse = true }
            .accessibilityLabel("Loading products")
    }
}
