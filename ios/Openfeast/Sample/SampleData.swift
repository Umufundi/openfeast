import Foundation

#if DEBUG
/// DEBUG-only fixtures for SwiftUI previews. Never hits production; shapes
/// match the live `restaurants.json` / `api/search` contracts exactly
/// (field names verified against the running site, not invented).
enum SampleData {
    static let restaurant = Restaurant(
        slug: "city-bistro-hoboken",
        name: "City Bistro",
        city: "Hoboken",
        cuisine: "American / Pizza",
        format: "aggregator_slice",
        url: "https://slicelife.com/restaurants/nj/hoboken/07030/city-bistro-hoboken/menu",
        lat: 40.744957,
        lng: -74.033792,
        scanned: true,
        items: 15
    )

    static let restaurants: [Restaurant] = [
        restaurant,
        Restaurant(
            slug: "panello-hoboken",
            name: "Panello",
            city: "Hoboken",
            cuisine: "Italian / Pizza",
            format: "aggregator_slice",
            url: "https://slicelife.com/restaurants/nj/hoboken/07030/panello/menu",
            lat: 40.746745,
            lng: -74.030067,
            scanned: true,
            items: 56
        ),
        Restaurant(
            slug: "osteria-giotto-montclair-yelp",
            name: "Osteria Giotto",
            city: "Montclair",
            cuisine: "Italian",
            format: "yelp_menu",
            url: "https://www.yelp.com/menu/osteria-giotto-montclair",
            lat: 40.828771,
            lng: -74.207922,
            scanned: true,
            items: 50
        )
    ]

    static let dish = Dish(
        id: "sample-1",
        name: "Tagliatelle al Tartufo",
        description: "Fresh egg pasta, black truffle, parmesan, brown butter.",
        section: "Pasta",
        cuisine: "Italian",
        restaurantName: "Osteria Giotto",
        restaurantURL: "https://www.yelp.com/menu/osteria-giotto-montclair",
        city: "Montclair",
        priceText: "$24",
        priceCents: 2400,
        dishCategory: "pasta",
        isVegan: false,
        isVegetarian: true,
        isGlutenFree: false,
        hasShellfish: false,
        hasNuts: false
    )

    static let dishes: [Dish] = [
        dish,
        Dish(
            id: "sample-2",
            name: "Grilled Branzino",
            description: "Whole roasted, lemon, capers, olive oil.",
            section: "Entrees",
            cuisine: "Italian",
            restaurantName: "City Bistro",
            restaurantURL: "https://slicelife.com/restaurants/nj/hoboken/07030/city-bistro-hoboken/menu",
            city: "Hoboken",
            priceText: "$29",
            priceCents: 2900,
            dishCategory: "seafood",
            isVegan: false,
            isVegetarian: false,
            isGlutenFree: true,
            hasShellfish: false,
            hasNuts: false
        )
    ]

    static let parsedMenu = ParsedMenu(
        restaurantName: "City Bistro",
        cuisineGuess: "American / Pizza",
        items: [
            MenuItem(name: "Margherita Pizza", price: "$18", description: "San Marzano tomato, fresh mozzarella, basil.", section: "Pizza", confidence: 0.94, needsReview: false),
            MenuItem(name: "Caesar Salad", price: "$12", description: nil, section: "Starters", confidence: 0.61, needsReview: true)
        ],
        error: nil,
        detail: nil
    )
}
#endif
