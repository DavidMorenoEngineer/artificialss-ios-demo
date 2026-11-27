import ComposableArchitecture
import SwiftUI

@main
struct ArtificialssDemoApp: App {
    private let store: StoreOf<PortfolioFeature> = {
        let demo = DemoOptions.current
        return Store(initialState: PortfolioFeature.State(
            query: demo.query ?? "",
            areaFilter: demo.area,
            statusFilter: demo.status,
            pendingProductID: demo.productID,
            pendingFullScreen: demo.immersive,
            pendingContact: demo.contact
        )) { PortfolioFeature() }
    }()

    private var isRunningUnitTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    init() {
        // Bold, tightly tracked titles that echo the site's display face. Colours are
        // dynamic, so light and dark mode both follow the system.
        let text = UIColor(AX.text)
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [.foregroundColor: text, .font: UIFont.systemFont(ofSize: 17, weight: .bold)]
        appearance.largeTitleTextAttributes = [.foregroundColor: text, .font: UIFont.systemFont(ofSize: 34, weight: .bold)]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            if isRunningUnitTests {
                // The unit-test host launches the app; keep it idle so it doesn't hit unimplemented test clients.
                Color.clear
            } else {
                PortfolioView(store: store)
                    .background(AX.bg.ignoresSafeArea())
            }
        }
    }
}
