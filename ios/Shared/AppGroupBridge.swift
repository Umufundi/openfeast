import Foundation

/// A share received from the OpenfeastShare extension: a restaurant/menu URL,
/// or freeform text (e.g. someone pastes a menu link into the share sheet from
/// Messages, or shares a page from Safari). The main app's Scan screen reads
/// this on foreground and offers to run it through `POST /api/parse-menu-url`,
/// the same endpoint openfeast.org/scan.html uses for a pasted URL.
struct SharedMenuPayload: Codable {
    let url: String?
    let text: String?
    let receivedAt: Date
}

/// Handoff between the OpenfeastShare extension and the main app, via the
/// `group.com.openfeast.ios` App Group container. The extension writes one
/// pending payload; the main app reads and clears it on foreground.
enum AppGroupBridge {
    static let groupID = "group.com.openfeast.ios"
    private static let fileName = "pending-share.json"

    private static var containerURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID)
    }

    static func store(_ payload: SharedMenuPayload) {
        guard let dir = containerURL else { return }
        let url = dir.appendingPathComponent(fileName)
        guard let data = try? JSONEncoder().encode(payload) else { return }
        try? data.write(to: url, options: .atomic)
    }

    static func consumePending() -> SharedMenuPayload? {
        guard let dir = containerURL else { return nil }
        let url = dir.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        let payload = try? JSONDecoder().decode(SharedMenuPayload.self, from: data)
        try? FileManager.default.removeItem(at: url)
        return payload
    }
}
