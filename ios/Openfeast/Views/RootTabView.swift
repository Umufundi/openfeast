import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var router: AppRouter

    var body: some View {
        TabView(selection: $router.tab) {
            NearbyView()
                .tabItem { Label("Nearby", systemImage: "map") }
                .tag(OFTab.nearby)

            SearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(OFTab.search)

            FeedView()
                .tabItem { Label("Feed", systemImage: "square.grid.2x2") }
                .tag(OFTab.feed)

            ScanView()
                .tabItem { Label("Scan", systemImage: "doc.text.viewfinder") }
                .tag(OFTab.scan)
        }
        .tint(OFColor.ink)
    }
}

#Preview {
    RootTabView().environmentObject(AppRouter.shared)
}
