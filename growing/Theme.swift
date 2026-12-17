import SwiftUI
import UIKit
import CoreText

// Colors and fonts matched to growingivy.xyz/pages/child-development-milestones.

// MARK: - Colors

extension Color {
    /// 0xRRGGBB → Color
    init(hex: UInt32) {
        self.init(uiColor: UIColor(hex: hex))
    }

    /// Light-mode brand color, with a system color for dark mode.
    init(light: UInt32, dark: UIColor) {
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : UIColor(hex: light) })
    }

    /// A darker version of this color, used for the raised 3D "edge".
    func darker(_ factor: CGFloat = 0.78) -> Color {
        Color(uiColor: UIColor { traits in
            let base = UIColor(self).resolvedColor(with: traits)
            var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            base.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
            return UIColor(hue: h, saturation: min(s * 1.08, 1), brightness: b * factor, alpha: a)
        })
    }

    // Site tokens (--ml-*)
    static let accent = Color(hex: 0x2E6B66)          // deep teal
    static let ink = Color(light: 0x24302E, dark: .label)
    static let muted = Color(light: 0x5D6B68, dark: .secondaryLabel)

    static let appBackground = Color(light: 0xFFFFFF, dark: .systemBackground)
    static let cardBackground = Color(light: 0xEEF3F2, dark: .secondarySystemBackground)
    static let edgeGray = Color(light: 0xD3DCDA, dark: .systemGray4)
    static let lockedGray = Color(light: 0xB7C2BF, dark: .systemGray3)
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

// MARK: - Meadow background (soft sage, shared by every tab)

extension Color {
    static let meadowTop = Color(light: 0xE6ECD8, dark: UIColor(hex: 0x1C221B))
    static let meadowBottom = Color(light: 0xD9E3C8, dark: UIColor(hex: 0x232B21))
}

extension View {
    /// The light green meadow behind each tab's main screens. Lists also need
    /// their own background hidden so the green shows through.
    func meadowBackground() -> some View {
        scrollContentBackground(.hidden)
            .background(
                LinearGradient(colors: [.meadowTop, .meadowBottom], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            )
    }
}

/// Reached milestones and completed trophies use the site's teal accent.
let reached = Color.accent
let reachedShade = Color.accent.darker(0.72)

// MARK: - Fonts (Figtree, bundled under Fonts/, SIL Open Font License)

enum Theme {
    private static let faces = ["Regular", "Medium", "SemiBold", "Bold", "ExtraBold", "Black"]

    /// Registers the bundled Figtree files once, on first use (also makes Xcode previews work).
    static let fontsRegistered: Bool = {
        for face in faces {
            let url = Bundle.main.url(forResource: "Figtree-\(face)", withExtension: "ttf")
                ?? Bundle.main.url(forResource: "Figtree-\(face)", withExtension: "ttf", subdirectory: "Fonts")
            if let url {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
        return true
    }()

    /// Registers fonts and styles the navigation and tab bars. Call once at launch.
    static func setUp() {
        _ = fontsRegistered

        let nav = UINavigationBar.appearance()
        if let large = UIFont(name: "Figtree-ExtraBold", size: 34),
           let small = UIFont(name: "Figtree-Bold", size: 17) {
            nav.largeTitleTextAttributes = [.font: large, .foregroundColor: UIColor(Color.ink)]
            nav.titleTextAttributes = [.font: small, .foregroundColor: UIColor(Color.ink)]
        }
        if let tab = UIFont(name: "Figtree-SemiBold", size: 10) {
            UITabBarItem.appearance().setTitleTextAttributes([.font: tab], for: .normal)
        }
    }

    static func faceName(_ weight: Font.Weight) -> String {
        switch weight {
        case .medium: "Figtree-Medium"
        case .semibold: "Figtree-SemiBold"
        case .bold: "Figtree-Bold"
        case .heavy: "Figtree-ExtraBold"
        case .black: "Figtree-Black"
        default: "Figtree-Regular"
        }
    }

    /// Default point sizes of the iOS text styles (they still scale with Dynamic Type).
    static func size(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: 34
        case .title: 28
        case .title2: 22
        case .title3: 20
        case .headline, .body: 17
        case .callout: 16
        case .subheadline: 15
        case .footnote: 13
        case .caption: 12
        case .caption2: 11
        default: 17
        }
    }
}

extension Font {
    /// Figtree at an iOS text style's size, scaling with the user's text size setting.
    static func brand(_ style: Font.TextStyle, _ weight: Font.Weight = .regular) -> Font {
        _ = Theme.fontsRegistered
        return .custom(Theme.faceName(weight), size: Theme.size(style), relativeTo: style)
    }
}
