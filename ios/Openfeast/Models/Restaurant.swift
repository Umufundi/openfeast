import Foundation
import CoreLocation

/// Matches the objects in `GET /restaurants.json`, the static seed list the
/// production site's map.html reads directly. Every field observed live
/// against https://openfeast.org/restaurants.json on 2026-08-21 (237 rows).
struct Restaurant: Codable, Identifiable, Hashable {
    let slug: String
    let name: String
    let city: String?
    let cuisine: String?
    let format: String?
    let url: String
    let lat: Double
    let lng: Double
    let scanned: Bool
    let items: Int

    var id: String { slug }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }
}
