import SwiftUI

/// Backed by `GET /api/feed?limit=N`, live-verified during this build:
/// `{"ok":true,"posts":[],"total":0}`. The endpoint is real and working; the
/// product is simply pre-launch with zero user posts yet. This view renders
/// that as a genuine empty state, not a fake populated feed.
struct FeedView: View {
    @State private var posts: [FeedPost] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var hasLoaded = false

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 0) {
                    if let errorMessage {
                        OFErrorBanner(message: errorMessage).padding(16)
                    }
                    if isLoading && !hasLoaded {
                        ProgressView().padding(.top, 60)
                    } else if posts.isEmpty && errorMessage == nil {
                        OFEmptyState(
                            systemImage: "camera",
                            title: "No plates yet",
                            message: "Openfeast is pre-launch: the feed endpoint works, but nobody has posted a dish here yet. Be the first once photo posting ships in this app."
                        )
                    } else {
                        ForEach(posts) { post in
                            FeedRow(post: post)
                            OFDivider()
                        }
                    }
                }
            }
            .background(OFColor.bg)
            .navigationTitle("Feed")
        }
        .task { await load() }
        .refreshable { await load() }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await OpenfeastAPI.feed()
            posts = response.posts ?? []
        } catch {
            errorMessage = "Could not load the feed: \(error.localizedDescription)"
        }
        isLoading = false
        hasLoaded = true
    }
}

private struct FeedRow: View {
    let post: FeedPost

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(OFColor.surface)
                .frame(width: 56, height: 56)
                .overlay(Image(systemName: "photo").foregroundColor(OFColor.ink3))
            VStack(alignment: .leading, spacing: 4) {
                Text(post.dishName ?? "Untitled dish")
                    .font(OFFont.body(14, weight: .semibold))
                    .foregroundColor(OFColor.ink)
                if let caption = post.caption, !caption.isEmpty {
                    Text(caption)
                        .font(OFFont.body(12))
                        .foregroundColor(OFColor.ink2)
                }
                if let cuisine = post.cuisine {
                    OFTag(text: cuisine, style: .warm)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    FeedView()
}
