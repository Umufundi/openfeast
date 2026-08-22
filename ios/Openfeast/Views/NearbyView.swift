import SwiftUI
import MapKit

/// The primary V1 screen. Backed by `GET /restaurants.json`, the one data
/// source in this product that is both real and freely, safely GET-able --
/// live-verified during this build to return 237 restaurants with scan
/// status, coordinates, cuisine, and source format. The scraping pipeline
/// behind this seed list (Toast, Square, Clover, Yelp, Slice, and more) is
/// documented separately at
/// ~/FY-Network/menu/MENU-SCRAPER-INVESTIGATION-2026-08-04.md.
struct NearbyView: View {
    @State private var restaurants: [Restaurant] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showList = true

    var body: some View {
        NavigationStack {
            Group {
                if showList {
                    listView
                } else {
                    mapView
                }
            }
            .navigationTitle("Nearby")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showList.toggle()
                    } label: {
                        Image(systemName: showList ? "map" : "list.bullet")
                    }
                }
            }
        }
        .task { await load() }
        .refreshable { await load() }
    }

    private var listView: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                if let errorMessage {
                    OFErrorBanner(message: errorMessage).padding(16)
                }
                if isLoading && restaurants.isEmpty {
                    ProgressView().padding(.top, 60)
                } else if restaurants.isEmpty && errorMessage == nil {
                    OFEmptyState(systemImage: "map", title: "No restaurants yet", message: "The seed index is empty right now.")
                } else {
                    ForEach(restaurants) { restaurant in
                        RestaurantRow(restaurant: restaurant)
                        OFDivider()
                    }
                }
            }
        }
        .background(OFColor.bg)
    }

    private var mapView: some View {
        Map {
            ForEach(restaurants) { restaurant in
                Marker(restaurant.name, coordinate: restaurant.coordinate)
                    .tint(restaurant.scanned ? OFColor.warm : OFColor.ink3)
            }
        }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            restaurants = try await OpenfeastAPI.restaurants()
        } catch {
            errorMessage = "Could not load restaurants: \(error.localizedDescription)"
        }
        isLoading = false
    }
}

private struct RestaurantRow: View {
    let restaurant: Restaurant

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(restaurant.name)
                    .font(OFFont.display(16, weight: .semibold))
                    .foregroundColor(OFColor.ink)
                HStack(spacing: 6) {
                    if let cuisine = restaurant.cuisine {
                        Text(cuisine)
                    }
                    if let city = restaurant.city {
                        Text("·")
                        Text(city)
                    }
                }
                .font(OFFont.body(13))
                .foregroundColor(OFColor.ink2)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 6) {
                if restaurant.scanned {
                    OFTag(text: "\(restaurant.items) dishes", style: .warm)
                } else {
                    OFTag(text: "Not scanned yet", style: .outline)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    NearbyView()
}
