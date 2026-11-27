import Foundation

/// Launch arguments that start the app in a specific state — used to make screenshots:
/// `-demoProduct lettras -demoImmersive -demoArea education -demoStatus alpha -demoQuery rust`.
/// They only feed the store's *initial state*; the reducer does the rest. Release builds ignore them.
struct DemoOptions {
    var productID: String?
    var immersive = false
    var contact = false
    var area: Area?
    var status: Status?
    var query: String?
    var scrollTo: String?

    #if DEBUG
    static let current: DemoOptions = {
        let args = ProcessInfo.processInfo.arguments
        func value(_ flag: String) -> String? {
            guard let i = args.firstIndex(of: flag), args.indices.contains(i + 1) else { return nil }
            return args[i + 1]
        }
        return DemoOptions(
            productID: value("-demoProduct"),
            immersive: args.contains("-demoImmersive"),
            contact: args.contains("-demoContact"),
            area: value("-demoArea").flatMap { raw in Area.allCases.first { $0.rawValue.lowercased() == raw.lowercased() } },
            status: value("-demoStatus").flatMap { raw in
                Status.allCases.first { $0.rawValue.lowercased().replacingOccurrences(of: " ", with: "-") == raw.lowercased() }
            },
            query: value("-demoQuery"),
            scrollTo: value("-demoScrollTo")
        )
    }()
    #else
    static let current = DemoOptions()
    #endif
}
