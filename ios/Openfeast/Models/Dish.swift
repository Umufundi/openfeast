import Foundation

/// A search result row from `POST /api/search`, matching search.html's
/// `dishCard(row)` / `openDishModal(d)` field reads exactly. All dietary and
/// allergen flags are optional booleans server-side, so they decode as
/// optionals here rather than defaulting to false -- "unknown" and "false"
/// are different facts about an allergen.
struct Dish: Codable, Identifiable, Hashable {
    let id: String?
    let name: String
    let description: String?
    let section: String?
    let cuisine: String?
    let restaurantName: String?
    let restaurantURL: String?
    let city: String?
    let priceText: String?
    let priceCents: Int?
    let dishCategory: String?
    let isVegan: Bool?
    let isVegetarian: Bool?
    let isGlutenFree: Bool?
    let hasShellfish: Bool?
    let hasNuts: Bool?

    enum CodingKeys: String, CodingKey {
        case id, name, description, section, cuisine
        case restaurantName = "restaurant_name"
        case restaurantURL = "restaurant_url"
        case city
        case priceText = "price_text"
        case priceCents = "price_cents"
        case dishCategory = "dish_category"
        case isVegan = "is_vegan"
        case isVegetarian = "is_vegetarian"
        case isGlutenFree = "is_gluten_free"
        case hasShellfish = "has_shellfish"
        case hasNuts = "has_nuts"
    }

    /// Stable identity for list rendering even when the server omits `id`
    /// (observed on some rows in manual response shapes upstream).
    var stableID: String {
        id ?? "\(restaurantURL ?? "")|\(section ?? "")|\(name)"
    }

    var displayPrice: String? {
        if let priceText, !priceText.trimmingCharacters(in: .whitespaces).isEmpty {
            return priceText
        }
        if let priceCents {
            return String(format: "$%.2f", Double(priceCents) / 100)
        }
        return nil
    }
}

/// `POST /api/search` response envelope: `{ results: [...] }` on success,
/// `{ error, detail }` on failure (search.html checks `data.error` first).
struct SearchResponse: Codable {
    let results: [Dish]?
    let error: String?
    let detail: String?
}

/// `POST /api/dish-detail` response: `{ similar: [Dish] }`, used to power the
/// "Also at these restaurants" price-compare list in the dish modal.
struct DishDetailResponse: Codable {
    let similar: [Dish]?
    let error: String?
}

/// `POST /api/render-dish` response: a base64 AI preview image.
struct RenderDishResponse: Codable {
    let imageB64: String?
    let mime: String?
    let error: String?

    enum CodingKeys: String, CodingKey {
        case imageB64 = "image_b64"
        case mime, error
    }
}
