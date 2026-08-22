import AppIntents

/// App Intents skeleton for Openfeast's primary actions. Per the same
/// posture as Rendus's intents: these open the app to the right screen
/// rather than acting fully headlessly, since the underlying network calls
/// (search, scan) are POST endpoints this build was told never to exercise
/// on its own, and a headless search/scan intent would need its own loading
/// and error UI that doesn't exist yet outside the app.
struct SearchDishesIntent: AppIntent {
    static var title: LocalizedStringResource = "Search Openfeast"
    static var description = IntentDescription("Search for a dish, craving, or restaurant on Openfeast.")
    static var openAppWhenRun: Bool = true

    @Parameter(title: "Query")
    var query: String?

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.tab = .search
        if let query, !query.isEmpty {
            AppRouter.shared.pendingSearchQuery = query
        }
        return .result()
    }
}

struct FindNearbyIntent: AppIntent {
    static var title: LocalizedStringResource = "Find Nearby Restaurants"
    static var description = IntentDescription("Open Openfeast's nearby restaurant list.")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.tab = .nearby
        return .result()
    }
}

struct ScanMenuIntent: AppIntent {
    static var title: LocalizedStringResource = "Scan a Menu"
    static var description = IntentDescription("Open Openfeast's menu scanner, optionally with a link already filled in.")
    static var openAppWhenRun: Bool = true

    @Parameter(title: "Menu URL")
    var url: String?

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.tab = .scan
        if let url, !url.isEmpty {
            AppRouter.shared.pendingScanURL = url
        }
        return .result()
    }
}

struct CheckFeedIntent: AppIntent {
    static var title: LocalizedStringResource = "Check Openfeast Feed"
    static var description = IntentDescription("Open the Openfeast activity feed.")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        AppRouter.shared.tab = .feed
        return .result()
    }
}

struct OpenfeastShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: SearchDishesIntent(),
            phrases: ["Search \(.applicationName)"],
            shortTitle: "Search",
            systemImageName: "magnifyingglass"
        )
        AppShortcut(
            intent: FindNearbyIntent(),
            phrases: ["Find nearby restaurants on \(.applicationName)"],
            shortTitle: "Nearby",
            systemImageName: "map"
        )
        AppShortcut(
            intent: ScanMenuIntent(),
            phrases: ["Scan a menu with \(.applicationName)"],
            shortTitle: "Scan Menu",
            systemImageName: "doc.text.viewfinder"
        )
        AppShortcut(
            intent: CheckFeedIntent(),
            phrases: ["Check my \(.applicationName) feed"],
            shortTitle: "Feed",
            systemImageName: "square.grid.2x2"
        )
    }
}
