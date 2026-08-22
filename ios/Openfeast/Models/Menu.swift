import Foundation

/// One item as parsed by `POST /api/parse-menu-url` or `/api/parse-menu`,
/// matching scan.html's `renderMenu(data)` reader (`item.name`, `item.price`,
/// `item.description`, `item.section`, `item.confidence`, `item.needs_review`).
struct MenuItem: Codable, Identifiable, Hashable {
    let name: String?
    let price: String?
    let description: String?
    let section: String?
    let confidence: Double?
    let needsReview: Bool?

    enum CodingKeys: String, CodingKey {
        case name, price, description, section, confidence
        case needsReview = "needs_review"
    }

    var id: String { "\(section ?? "")|\(name ?? "")" }
}

/// The parsed-menu envelope from `/api/parse-menu-url` and `/api/parse-menu`.
struct ParsedMenu: Codable {
    let restaurantName: String?
    let cuisineGuess: String?
    let items: [MenuItem]?
    let error: String?
    let detail: String?

    enum CodingKeys: String, CodingKey {
        case restaurantName = "restaurant_name"
        case cuisineGuess = "cuisine_guess"
        case items, error, detail
    }
}
