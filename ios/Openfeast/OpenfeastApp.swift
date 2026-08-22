import SwiftUI

@main
struct OpenfeastApp: App {
    @StateObject private var router = AppRouter.shared

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(router)
                .onOpenURL { url in
                    router.handle(url: url)
                }
                .task {
                    router.checkPendingShare()
                    applyDebugLaunchDeepLinkIfPresent()
                    applyDebugLaunchTabIfPresent()
                }
        }
    }

    /// Test-only hook, mirrors Rendus's pattern (ios/README.md there explains
    /// why): `SIMCTL_CHILD_OPENFEAST_DEBUG_DEEPLINK=openfeast://search?q=ramen`
    /// lets `xcrun simctl launch` exercise `AppRouter.handle(url:)` in-process
    /// without the Springboard "Open in Openfeast?" confirmation sheet that
    /// `simctl openurl` triggers for custom schemes. DEBUG builds only.
    private func applyDebugLaunchDeepLinkIfPresent() {
        #if DEBUG
        guard let raw = ProcessInfo.processInfo.environment["OPENFEAST_DEBUG_DEEPLINK"],
              let url = URL(string: raw) else { return }
        AppRouter.shared.handle(url: url)
        #endif
    }

    /// `SIMCTL_CHILD_OPENFEAST_DEBUG_TAB=nearby|search|feed|scan` jumps
    /// straight to a tab at launch for scripted screenshot verification.
    private func applyDebugLaunchTabIfPresent() {
        #if DEBUG
        if let raw = ProcessInfo.processInfo.environment["OPENFEAST_DEBUG_TAB"],
           let tab = OFTab(rawValue: raw) {
            AppRouter.shared.tab = tab
        }
        #endif
    }
}
