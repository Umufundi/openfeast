import Foundation

/// One turn in the menu-scan chat, matching scan.html's `chatHistory` array
/// sent verbatim as `{ messages, menu }` to `POST /api/chat`.
struct ChatMessage: Codable, Identifiable, Hashable {
    enum Role: String, Codable {
        case user, assistant
    }

    let role: Role
    let content: String

    /// Not sent to the server; local list-rendering identity only.
    var id: String { "\(role.rawValue)|\(content)" }
}

struct ChatResponse: Codable {
    let reply: String?
    let error: String?
}
