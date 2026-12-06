import SwiftUI
import UIKit

/// The design's palette, taken as-is from the prototype.
enum Theme {
    static let background = Color(hex: 0xF3F6FA)
    static let surface = Color.white
    static let ink = Color(hex: 0x14263A)
    static let muted = Color(hex: 0x5B6B7C)
    static let accent = Color(hex: 0x1475C5)
    static let accentPressed = Color(hex: 0x0F63A8)
    static let navy = Color(hex: 0x0A3C64)
    static let accentSoft = Color(hex: 0xE6F1FB)
    static let tableHeader = Color(hex: 0xEEF5FC)
    static let border = Color(hex: 0xCCD8E5)
    static let borderStrong = Color(hex: 0x9DB8D3)
    static let divider = Color(hex: 0xE3EAF2)
    static let chevron = Color(hex: 0x9DB0C3)
    static let axisLabel = Color(hex: 0x8A99A8)
    static let futureDay = Color(hex: 0xC3CDD8)
    static let rowPressed = Color(hex: 0xF6FAFE)
    static let danger = Color(hex: 0xC62828)
    static let dangerBorder = Color(hex: 0xE7B4B4)
    static let up = Color(hex: 0x1B7F4B)
    static let cardShadow = Color(hex: 0x0A3C64, opacity: 0.06)
    static let focusRing = Color(hex: 0x1475C5, opacity: 0.15)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }
}

/// Open Sans for text and Inter for numbers, as in the design. Both are
/// bundled (`Fonts/`, listed under `UIAppFonts`) and scale with Dynamic Type.
enum Sans: String {
    case regular = "OpenSans-Regular"
    case italic = "OpenSans-Italic"
    case semibold = "OpenSans-SemiBold"
    case bold = "OpenSans-Bold"
}

enum Numeric: String {
    case regular = "Inter-Regular"
    case medium = "Inter-Medium"
    case semibold = "Inter-SemiBold"
    case bold = "Inter-Bold"
}

extension Font {
    static func sans(_ size: CGFloat, _ face: Sans = .regular) -> Font {
        .custom(face.rawValue, size: size, relativeTo: textStyle(for: size))
    }

    static func numeric(_ size: CGFloat, _ face: Numeric = .medium) -> Font {
        .custom(face.rawValue, size: size, relativeTo: textStyle(for: size))
    }

    /// Big titles grow more slowly with Dynamic Type than body text.
    private static func textStyle(for size: CGFloat) -> Font.TextStyle {
        size >= 26 ? .title : .body
    }
}

extension UIFont {
    static func sans(_ size: CGFloat, _ face: Sans = .regular) -> UIFont {
        UIFont(name: face.rawValue, size: size) ?? .systemFont(ofSize: size)
    }
}

/// The navigation and tab bars, styled as in the design.
enum Appearance {
    static func apply() {
        let accent = UIColor(hex: 0x1475C5)

        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor(hex: 0xF3F6FA)
        nav.shadowColor = .clear
        let back = backArrow()
        nav.setBackIndicatorImage(back, transitionMaskImage: back)
        let button = UIBarButtonItemAppearance(style: .plain)
        button.normal.titleTextAttributes = [.font: UIFont.sans(15, .semibold), .foregroundColor: accent]
        nav.backButtonAppearance = button
        nav.buttonAppearance = button
        nav.doneButtonAppearance = button
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().tintColor = accent

        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = UIColor(white: 1, alpha: 0.96)
        tab.shadowColor = UIColor(hex: 0xCCD8E5)
        let font = UIFont.sans(10.5, .semibold)
        for item in [tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance] {
            // The design dims the whole inactive tab to half opacity.
            item.normal.iconColor = accent.withAlphaComponent(0.5)
            item.normal.titleTextAttributes = [.font: font, .foregroundColor: UIColor(hex: 0x5B6B7C, alpha: 0.5)]
            item.selected.iconColor = accent
            item.selected.titleTextAttributes = [.font: font, .foregroundColor: accent]
        }
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab
    }

    /// The design's arrow, at the 20 pt it's drawn at next to "History".
    private static func backArrow() -> UIImage? {
        guard let icon = UIImage(named: "IconBack") else { return nil }
        let size = CGSize(width: 20, height: 20)
        let image = UIGraphicsImageRenderer(size: size).image { _ in
            icon.withTintColor(.black).draw(in: CGRect(origin: .zero, size: size))
        }
        return image.withRenderingMode(.alwaysTemplate)
    }
}
