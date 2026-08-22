import Foundation
import SwiftUI

enum OFTab: String {
    case nearby, search, feed, scan
}

/// Central router: owns tab state, deep-link parsing (both the `openfeast://`
/// custom scheme fallback and the `https://openfeast.org` Universal Link
/// once the owner hosts the AASA file -- see ios/README.md), and pending
/// state handed off from the Share Extension.
///
/// Site pages this maps: `/` -> nearby, `/search.html` -> search,
/// `/map.html` -> nearby, `/feed.html` -> feed, `/scan.html` -> scan.
/// `/split.html` is not a routed tab in V1 (see README "What's stubbed");
/// a split link deep-linked in is captured and surfaced as a banner on the
/// Scan tab rather than silently dropped.
@MainActor
final class AppRouter: ObservableObject {
    static let shared = AppRouter()

    @Published var tab: OFTab = .nearby
    @Published var pendingSearchQuery: String?
    @Published var pendingScanURL: String?
    @Published var pendingSplitID: String?

    private init() {}

    func handle(url: URL) {
        // openfeast://search?q=ramen  or  https://openfeast.org/search.html?q=ramen
        let host = url.host?.lowercased()
        let path = url.path.lowercased()
        let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []

        func value(_ name: String) -> String? {
            query.first(where: { $0.name == name })?.value
        }

        switch true {
        case path.hasSuffix("search.html") || host == "search":
            tab = .search
            pendingSearchQuery = value("q")

        case path.hasSuffix("map.html") || host == "map" || host == "nearby":
            tab = .nearby

        case path.hasSuffix("feed.html") || host == "feed":
            tab = .feed

        case path.hasSuffix("scan.html") || host == "scan":
            tab = .scan
            if let prefill = value("prefill") { pendingScanURL = prefill }

        case path.hasSuffix("split.html") || host == "split":
            tab = .scan
            pendingSplitID = value("id")

        default:
            tab = .nearby
        }
    }

    /// Called on scene foreground. Picks up a share handed off by
    /// OpenfeastShare via the App Group, and routes to Scan to act on it.
    func checkPendingShare() {
        guard let payload = AppGroupBridge.consumePending() else { return }
        tab = .scan
        if let url = payload.url {
            pendingScanURL = url
        } else if let text = payload.text {
            // A shared plain-text menu link often arrives as raw text, not a
            // recognized URL attachment type (e.g. pasted from Messages).
            if let url = URL(string: text), url.scheme?.hasPrefix("http") == true {
                pendingScanURL = text
            }
        }
    }
}
