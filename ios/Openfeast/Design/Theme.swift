import SwiftUI

// Design tokens read directly off openfeast.org's own CSS custom properties
// (view-source on `/`), not invented. One committed light look, colors always
// explicit. Openfeast's own hero eyebrow ("--warm: #BC9B77") is a warm tan,
// hue ~31 degrees -- nowhere near the banned 155-205 teal/cyan band, and
// distinct from Rendus's paper/ink/lime receipt palette by design: this is a
// food-editorial identity, not a receipt.
enum OFColor {
    static let bg = Color(hex: 0xFFFFFF)
    static let surface = Color(hex: 0xFAFAFA)
    static let ink = Color(hex: 0x0A0A0A)
    static let ink2 = Color(hex: 0x4A4A4A)
    static let ink3 = Color(hex: 0x8A8A8A)
    static let hair = Color(hex: 0xECECEC)
    static let warm = Color(hex: 0xBC9B77)
    static let warmSoft = Color(hex: 0xBC9B77).opacity(0.10)
}

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xff) / 255
        let g = Double((hex >> 8) & 0xff) / 255
        let b = Double(hex & 0xff) / 255
        self.init(red: r, green: g, blue: b)
    }
}

enum OFFont {
    // openfeast.org loads Fraunces for display type. Fraunces isn't bundled
    // in this build (no font files were shipped with the site or the repo),
    // so `.serif` (New York on iOS) stands in -- same shape language
    // (high-contrast serif for headlines), not a pixel match. Swap for a
    // bundled Fraunces .ttf when the owner sources licensing/files for it.
    static func display(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    // openfeast.org's body font is Inter; system SF Pro is the closest
    // bundled equivalent and is what this build uses for all body/UI text.
    static func body(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }
}
