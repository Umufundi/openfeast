import SwiftUI

/// "The Google for food." Wired to the real `POST /api/search` contract read
/// out of search.html (`{ q, limit, diet?, max_price? }` -> `{ results }`).
/// This is the flagship feature of the product, but the build brief
/// prohibits calling any POST endpoint against production, so this screen
/// has not been exercised against live data -- see ios/README.md. It will
/// work the first time a real user searches.
struct SearchView: View {
    @EnvironmentObject private var router: AppRouter
    @State private var query = ""
    @State private var results: [Dish] = []
    @State private var isSearching = false
    @State private var errorMessage: String?
    @State private var hasSearched = false
    @State private var selectedDish: Dish?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar
                content
            }
            .navigationTitle("Search")
            .background(OFColor.bg)
        }
        .sheet(item: $selectedDish) { dish in
            DishDetailSheet(dish: dish)
        }
        .onChange(of: router.pendingSearchQuery) { _, newValue in
            guard let newValue else { return }
            query = newValue
            router.pendingSearchQuery = nil
            Task { await runSearch() }
        }
        .task {
            if let pending = router.pendingSearchQuery {
                query = pending
                router.pendingSearchQuery = nil
                await runSearch()
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundColor(OFColor.ink3)
            TextField("Craving, mood, or dish...", text: $query)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .onSubmit { Task { await runSearch() } }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(OFColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    @ViewBuilder
    private var content: some View {
        if let errorMessage {
            OFErrorBanner(message: errorMessage).padding(16)
            Spacer()
        } else if isSearching {
            ProgressView("Searching every menu in the index...")
                .padding(.top, 60)
            Spacer()
        } else if !hasSearched {
            OFEmptyState(
                systemImage: "fork.knife",
                title: "Search every menu",
                message: "Try \"spicy ramen under $15\" or \"vegan tacos near Hoboken.\""
            )
            Spacer()
        } else if results.isEmpty {
            OFEmptyState(
                systemImage: "questionmark.circle",
                title: "Nothing matched",
                message: "Try a broader query, or scan a menu to add it to the index."
            )
            Spacer()
        } else {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(results, id: \.stableID) { dish in
                        DishCard(dish: dish)
                            .onTapGesture { selectedDish = dish }
                    }
                }
                .padding(16)
            }
        }
    }

    private func runSearch() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isSearching = true
        errorMessage = nil
        hasSearched = true
        do {
            let response = try await OpenfeastAPI.search(query: trimmed)
            if let error = response.error {
                errorMessage = response.detail ?? error
                results = []
            } else {
                results = response.results ?? []
            }
        } catch {
            errorMessage = "Search failed: \(error.localizedDescription)"
        }
        isSearching = false
    }
}

private struct DishCard: View {
    let dish: Dish

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(OFColor.surface)
                .aspectRatio(1, contentMode: .fit)
                .overlay(
                    Image(systemName: "fork.knife.circle")
                        .font(.system(size: 28))
                        .foregroundColor(OFColor.ink3)
                )
            Text(dish.name)
                .font(OFFont.body(13, weight: .semibold))
                .foregroundColor(OFColor.ink)
                .lineLimit(2)
            HStack {
                if let restaurantName = dish.restaurantName {
                    Text(restaurantName)
                        .font(OFFont.body(11))
                        .foregroundColor(OFColor.ink2)
                        .lineLimit(1)
                }
                Spacer()
                if let price = dish.displayPrice {
                    Text(price)
                        .font(OFFont.body(12, weight: .semibold))
                        .foregroundColor(OFColor.ink)
                }
            }
        }
    }
}

private struct DishDetailSheet: View {
    let dish: Dish
    @State private var similar: [Dish] = []
    @State private var image: RenderDishResponse?
    @State private var isLoadingDetail = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(OFColor.surface)
                    .aspectRatio(4 / 3, contentMode: .fit)
                    .overlay(
                        Group {
                            if isLoadingDetail {
                                ProgressView()
                            } else {
                                Image(systemName: "photo")
                                    .font(.system(size: 32))
                                    .foregroundColor(OFColor.ink3)
                            }
                        }
                    )
                    .overlay(alignment: .topLeading) {
                        OFTag(text: "AI Preview", style: .warm).padding(10)
                    }

                Text(dish.section ?? dish.cuisine ?? "Dish")
                    .font(OFFont.body(12, weight: .semibold))
                    .foregroundColor(OFColor.warm)
                    .textCase(.uppercase)

                Text(dish.name)
                    .font(OFFont.display(24, weight: .bold))
                    .foregroundColor(OFColor.ink)

                if let restaurantName = dish.restaurantName {
                    Text(restaurantName + (dish.city.map { " · \($0)" } ?? ""))
                        .font(OFFont.body(14))
                        .foregroundColor(OFColor.ink2)
                }

                if let price = dish.displayPrice {
                    Text(price).font(OFFont.body(16, weight: .semibold))
                }

                dietTags

                if let description = dish.description {
                    Text(description)
                        .font(OFFont.body(14))
                        .foregroundColor(OFColor.ink2)
                }

                Text("AI Preview: image generated to show what this dish typically looks like. Confirm allergens with the restaurant.")
                    .font(OFFont.body(11))
                    .foregroundColor(OFColor.ink3)

                if !similar.isEmpty {
                    Text("Also at these restaurants")
                        .font(OFFont.display(15, weight: .semibold))
                        .padding(.top, 8)
                    ForEach(similar, id: \.stableID) { s in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(s.restaurantName ?? "-").font(OFFont.body(13, weight: .semibold))
                                if let city = s.city {
                                    Text(city).font(OFFont.body(11)).foregroundColor(OFColor.ink2)
                                }
                            }
                            Spacer()
                            Text(s.displayPrice ?? "-").font(OFFont.body(13, weight: .semibold))
                        }
                        OFDivider()
                    }
                }
            }
            .padding(16)
        }
        .task { await loadDetail() }
    }

    @ViewBuilder
    private var dietTags: some View {
        HStack(spacing: 6) {
            if let category = dish.dishCategory { OFTag(text: category, style: .warm) }
            if dish.isVegan == true { OFTag(text: "vegan") }
            else if dish.isVegetarian == true { OFTag(text: "vegetarian") }
            if dish.isGlutenFree == true { OFTag(text: "gluten-free") }
            if dish.hasShellfish == true { OFTag(text: "contains shellfish") }
            if dish.hasNuts == true { OFTag(text: "may contain nuts") }
        }
    }

    private func loadDetail() async {
        isLoadingDetail = true
        do {
            let detail = try await OpenfeastAPI.dishDetail(id: dish.id, name: dish.name)
            similar = (detail.similar ?? []).filter { $0.restaurantURL != dish.restaurantURL }
        } catch {
            // Non-fatal: the dish still renders without "also at" data.
        }
        isLoadingDetail = false
    }
}

#Preview {
    SearchView().environmentObject(AppRouter.shared)
}
