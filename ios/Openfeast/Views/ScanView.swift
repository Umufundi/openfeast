import SwiftUI

/// URL-based menu scan, wired to `POST /api/parse-menu-url` (`{ url }` ->
/// `{ restaurant_name, cuisine_guess, items: [...] }`), the same fallback
/// path scan.html itself uses for non-streaming URL parses. This is also
/// where a link handed off from the OpenfeastShare extension, or a deep
/// link into `/scan.html?prefill=...`, lands.
///
/// Out of scope for this pass, and honestly marked as such rather than
/// half-built: photo/PDF menu capture (`POST /api/parse-menu`, multipart
/// image flow) and the in-scan chat (`POST /api/chat`). Both are wired in
/// `OpenfeastAPI` with the exact contract read from scan.html, but have no
/// UI here yet. See ios/README.md "What's implemented vs. stubbed."
struct ScanView: View {
    @EnvironmentObject private var router: AppRouter
    @State private var urlText = ""
    @State private var menu: ParsedMenu?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var splitBanner: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let splitBanner {
                        splitBannerView(splitBanner)
                    }

                    Text("Paste a menu link")
                        .font(OFFont.display(18, weight: .semibold))
                        .foregroundColor(OFColor.ink)

                    HStack(spacing: 10) {
                        TextField("https://restaurant.com/menu", text: $urlText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(OFColor.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    OFPrimaryButton(title: "Scan menu", isLoading: isLoading) {
                        Task { await scan() }
                    }
                    .disabled(urlText.trimmingCharacters(in: .whitespaces).isEmpty)

                    if let errorMessage {
                        OFErrorBanner(message: errorMessage)
                    }

                    if let menu {
                        menuResult(menu)
                    } else if !isLoading {
                        OFEmptyState(
                            systemImage: "doc.text.viewfinder",
                            title: "Turn any menu into data",
                            message: "Paste a restaurant or menu URL above, or share one into Openfeast from Safari or Messages."
                        )
                    }
                }
                .padding(16)
            }
            .background(OFColor.bg)
            .navigationTitle("Scan")
        }
        .onChange(of: router.pendingScanURL) { _, newValue in
            guard let newValue else { return }
            urlText = newValue
            router.pendingScanURL = nil
            Task { await scan() }
        }
        .onChange(of: router.pendingSplitID) { _, newValue in
            guard let newValue else { return }
            splitBanner = newValue
            router.pendingSplitID = nil
        }
        .task {
            if let pendingURL = router.pendingScanURL {
                urlText = pendingURL
                router.pendingScanURL = nil
                await scan()
            }
            if let splitID = router.pendingSplitID {
                splitBanner = splitID
                router.pendingSplitID = nil
            }
        }
    }

    private func splitBannerView(_ splitID: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Bill split shared with you")
                .font(OFFont.body(13, weight: .semibold))
                .foregroundColor(OFColor.ink)
            Text("Split #\(splitID) opened from a link. Bill splitting isn't built into this app yet; open it on openfeast.org/split.html?id=\(splitID) for now.")
                .font(OFFont.body(12))
                .foregroundColor(OFColor.ink2)
            Link("Open on openfeast.org", destination: URL(string: "https://openfeast.org/split.html?id=\(splitID)")!)
                .font(OFFont.body(12, weight: .semibold))
                .foregroundColor(OFColor.warm)
        }
        .padding(12)
        .background(OFColor.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    @ViewBuilder
    private func menuResult(_ menu: ParsedMenu) -> some View {
        if let error = menu.error {
            OFErrorBanner(message: menu.detail ?? error)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(menu.restaurantName ?? "Restaurant")
                        .font(OFFont.display(20, weight: .bold))
                    Spacer()
                }
                if let cuisine = menu.cuisineGuess {
                    OFTag(text: cuisine, style: .warm)
                }
                let items = menu.items ?? []
                Text("\(items.count) dishes parsed")
                    .font(OFFont.body(12))
                    .foregroundColor(OFColor.ink2)

                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(item.name ?? "Untitled dish")
                                .font(OFFont.body(14, weight: .semibold))
                            if item.needsReview == true {
                                OFTag(text: "Needs review")
                            }
                            Spacer()
                            if let price = item.price {
                                Text(price).font(OFFont.body(13, weight: .semibold))
                            }
                        }
                        if let description = item.description {
                            Text(description)
                                .font(OFFont.body(12))
                                .foregroundColor(OFColor.ink2)
                        }
                    }
                    OFDivider()
                }
            }
        }
    }

    private func scan() async {
        let trimmed = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        isLoading = true
        errorMessage = nil
        menu = nil
        do {
            menu = try await OpenfeastAPI.parseMenuURL(trimmed)
        } catch {
            errorMessage = "Scan failed: \(error.localizedDescription)"
        }
        isLoading = false
    }
}

#Preview {
    ScanView().environmentObject(AppRouter.shared)
}
