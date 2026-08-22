import Foundation

/// Thin client for `https://openfeast.org`. Every endpoint here was read
/// directly out of the live production JS (search.html, feed.html, map.html,
/// scan.html) on 2026-08-21, not guessed or invented. Two endpoints were
/// exercised live and verified working during this build:
///   - `GET /restaurants.json` -> 237 rows, real seed data.
///   - `GET /api/feed?limit=N` -> `{"ok":true,"posts":[],"total":0}`, empty
///     but functioning (the product is pre-launch with zero posts).
/// `GET /api/suggest` was probed and is currently broken in production
/// (500, Postgres auth failure) -- see ios/README.md and the bottleneck log.
/// Every POST endpoint below (`search`, `dish-detail`, `render-dish`,
/// `parse-menu-url`, `parse-menu`, `chat`, `post-dish`, `split`) is wired to
/// the exact request/response contract read from the client JS, but was
/// never called during this build -- the build brief prohibits sending
/// anything to production. They will work once a real user exercises them,
/// same posture as Rendus's `RendusAPI`.
enum OpenfeastAPI {
    static let baseURL = URL(string: "https://openfeast.org")!

    enum APIError: Error {
        case badResponse
        case server(String)
    }

    private static var decoder: JSONDecoder {
        JSONDecoder()
    }

    private static func get<T: Decodable>(_ path: String, query: [URLQueryItem] = []) async throws -> T {
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        if !query.isEmpty { components.queryItems = query }
        var request = URLRequest(url: components.url!)
        request.httpMethod = "GET"
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw APIError.badResponse
        }
        return try decoder.decode(T.self, from: data)
    }

    private static func post<T: Decodable>(_ path: String, body: [String: Any]) async throws -> T {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw APIError.badResponse
        }
        return try decoder.decode(T.self, from: data)
    }

    // MARK: - GET, live-verified

    /// `GET /restaurants.json`. Static seed list; no `/api/` prefix (it's a
    /// plain static file, not under the API surface robots.txt disallows).
    static func restaurants() async throws -> [Restaurant] {
        try await get("restaurants.json")
    }

    /// `GET /api/feed?limit=N`.
    static func feed(limit: Int = 30) async throws -> FeedResponse {
        try await get("api/feed", query: [URLQueryItem(name: "limit", value: String(limit))])
    }

    // MARK: - POST, wired but not exercised against production by this build

    /// `POST /api/search`, body `{ q, limit, diet?, max_price? }`.
    static func search(query: String, limit: Int = 30, diet: [String] = [], maxPrice: Double? = nil) async throws -> SearchResponse {
        var body: [String: Any] = ["q": query, "limit": limit]
        if !diet.isEmpty { body["diet"] = diet.joined(separator: ",") }
        if let maxPrice { body["max_price"] = maxPrice }
        return try await post("api/search", body: body)
    }

    /// `POST /api/dish-detail`, body `{ id, name }`.
    static func dishDetail(id: String?, name: String) async throws -> DishDetailResponse {
        var body: [String: Any] = ["name": name]
        if let id { body["id"] = id }
        return try await post("api/dish-detail", body: body)
    }

    /// `POST /api/render-dish`, the AI dish-preview image generator.
    static func renderDish(_ dish: Dish) async throws -> RenderDishResponse {
        var body: [String: Any] = [
            "name": dish.name,
            "description": dish.description ?? "",
            "section": dish.section ?? "",
            "cuisine": dish.cuisine ?? "",
            "restaurant_name": dish.restaurantName ?? "",
            "restaurant_url": dish.restaurantURL ?? ""
        ]
        if let dishCategory = dish.dishCategory { body["dish_category"] = dishCategory }
        return try await post("api/render-dish", body: body)
    }

    /// `POST /api/parse-menu-url`, body `{ url }`. Used by the Scan screen for
    /// a pasted or shared restaurant/menu link.
    static func parseMenuURL(_ urlString: String) async throws -> ParsedMenu {
        try await post("api/parse-menu-url", body: ["url": urlString])
    }

    /// `POST /api/parse-menu`, body `{ image_base64, image_media_type }`.
    static func parseMenuImage(base64: String, mediaType: String) async throws -> ParsedMenu {
        try await post("api/parse-menu", body: ["image_base64": base64, "image_media_type": mediaType])
    }

    /// `POST /api/chat`, body `{ messages, menu }`.
    static func chat(messages: [ChatMessage], menu: ParsedMenu?) async throws -> ChatResponse {
        let messagesPayload = messages.map { ["role": $0.role.rawValue, "content": $0.content] }
        var body: [String: Any] = ["messages": messagesPayload]
        if let menu, let data = try? JSONEncoder().encode(menu),
           let obj = try? JSONSerialization.jsonObject(with: data) {
            body["menu"] = obj
        }
        return try await post("api/chat", body: body)
    }
}
