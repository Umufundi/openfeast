import SwiftUI

/// A status/tag pill. Meaning is carried by fill + label, never by a
/// left-edge accent border (house rule: no border-left accents anywhere).
struct OFTag: View {
    enum Style {
        case outline
        case filled(Color)
        case warm
    }

    let text: String
    var style: Style = .outline

    var body: some View {
        Text(text)
            .font(OFFont.body(11, weight: .semibold))
            .textCase(.uppercase)
            .tracking(0.4)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(background)
            .foregroundColor(foreground)
            .clipShape(Capsule())
            .overlay(
                Capsule().strokeBorder(borderColor, lineWidth: borderColor == .clear ? 0 : 1)
            )
    }

    private var background: Color {
        switch style {
        case .outline: return .clear
        case .filled(let c): return c
        case .warm: return OFColor.warmSoft
        }
    }

    private var foreground: Color {
        switch style {
        case .outline: return OFColor.ink2
        case .filled: return .white
        case .warm: return OFColor.warm
        }
    }

    private var borderColor: Color {
        switch style {
        case .outline: return OFColor.hair
        default: return .clear
        }
    }
}

/// A full-width hairline row divider. Matches openfeast.org's `--hair`
/// separator, used consistently instead of any edge-accent treatment.
struct OFDivider: View {
    var body: some View {
        Rectangle().fill(OFColor.hair).frame(height: 1)
    }
}

/// A simple, honest empty state: icon glyph, message, optional action.
/// Used by every screen backed by a real-but-currently-empty endpoint
/// (Feed today) rather than faking placeholder content.
struct OFEmptyState: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 32, weight: .light))
                .foregroundColor(OFColor.ink3)
            Text(title)
                .font(OFFont.display(18, weight: .semibold))
                .foregroundColor(OFColor.ink)
            Text(message)
                .font(OFFont.body(14))
                .foregroundColor(OFColor.ink2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

/// A network/server error banner. Full-perimeter card, no left-edge accent;
/// severity is carried by the warm-tinted background and the icon, not a rule.
struct OFErrorBanner: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
                .foregroundColor(OFColor.warm)
            Text(message)
                .font(OFFont.body(13))
                .foregroundColor(OFColor.ink2)
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(OFColor.warmSoft)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(OFColor.warm.opacity(0.3), lineWidth: 1)
        )
    }
}

struct OFPrimaryButton: View {
    let title: String
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView().tint(.white)
                }
                Text(title).font(OFFont.body(15, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(OFColor.ink)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .disabled(isLoading)
    }
}
