import Foundation

/// A post from `GET /api/feed?limit=N`. Live-verified 2026-08-21: the feed is
/// real and returns `{"ok":true,"posts":[],"total":0}` -- the endpoint works,
/// the product is simply pre-launch and has zero posts yet. Fields below are
/// inferred from feed.html's `makePost(post)` reader and `POST /api/post-dish`'s
/// request body (photo/caption/lat/lng), not yet observed on a populated row,
/// so every field is optional and the view must degrade gracefully.
struct FeedPost: Codable, Identifiable, Hashable {
    let id: String?
    let dishName: String?
    let cuisine: String?
    let caption: String?
    let photoURL: String?
    let lat: Double?
    let lng: Double?
    let createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case dishName = "dish_name"
        case cuisine, caption
        case photoURL = "photo_url"
        case lat, lng
        case createdAt = "created_at"
    }

    var stableID: String { id ?? "\(dishName ?? "")|\(createdAt ?? "")" }
}

struct FeedResponse: Codable {
    let ok: Bool?
    let posts: [FeedPost]?
    let total: Int?
    let error: String?
}
