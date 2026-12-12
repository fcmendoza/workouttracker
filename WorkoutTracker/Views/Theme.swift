import SwiftUI
import UIKit

/// One theme's colours, named after the prototype's CSS variables (`--ac`, `--bg`…).
/// The light values are the original design's; Drip's are v7's `TH_NEON`.
struct Palette {
    struct RGBA {
        var hex: UInt32
        var alpha: Double = 1

        var color: Color { Color(hex: hex, opacity: alpha) }
        var uiColor: UIColor { UIColor(hex: hex, alpha: alpha) }
    }

    var background: RGBA      // --bg: stepper ends, the screen behind Blue's cards
    var surface: RGBA         // --surf: cards, sheets, fields
    var ink: RGBA             // --tx
    var muted: RGBA           // --mu
    var accent: RGBA          // --ac
    var accentPressed: RGBA   // --ach
    var navy: RGBA            // --acd: text on the soft accent
    var onAccent: RGBA        // --on-ac: text on solid accent
    var accentSoft: RGBA      // --tint
    var setBadge: RGBA        // the set number's circle
    var border: RGBA          // --bd
    var borderStrong: RGBA    // --bd2
    var divider: RGBA         // --div
    var chevron: RGBA         // the › at the end of rows
    var axisLabel: RGBA       // --fa
    var futureDay: RGBA       // --dis
    var rowPressed: RGBA      // --hov
    var danger: RGBA          // --dng
    var dangerBorder: RGBA    // --dngbd
    var up: RGBA              // --pos
    var focusRing: RGBA       // --a2
    var chartArea: RGBA       // --a1
    var tabBar: RGBA          // --bar
    /// --scr: the screen, top to bottom. One stop for a flat colour.
    var screen: [(color: RGBA, location: Double)]

    static let blue = Palette(
        background: .init(hex: 0xF3F6FA), surface: .init(hex: 0xFFFFFF),
        ink: .init(hex: 0x14263A), muted: .init(hex: 0x5B6B7C),
        accent: .init(hex: 0x1475C5), accentPressed: .init(hex: 0x0F63A8), navy: .init(hex: 0x0A3C64),
        onAccent: .init(hex: 0xFFFFFF), accentSoft: .init(hex: 0xE6F1FB), setBadge: .init(hex: 0xEEF5FC),
        border: .init(hex: 0xCCD8E5), borderStrong: .init(hex: 0x9DB8D3), divider: .init(hex: 0xE3EAF2),
        chevron: .init(hex: 0x9DB0C3), axisLabel: .init(hex: 0x8A99A8), futureDay: .init(hex: 0xC3CDD8),
        rowPressed: .init(hex: 0xF6FAFE), danger: .init(hex: 0xC62828), dangerBorder: .init(hex: 0xE7B4B4),
        up: .init(hex: 0x1B7F4B), focusRing: .init(hex: 0x1475C5, alpha: 0.15),
        chartArea: .init(hex: 0x1475C5, alpha: 0.08), tabBar: .init(hex: 0xFFFFFF, alpha: 0.96),
        screen: [(.init(hex: 0xF3F6FA), 0)]
    )

    static let drip = Palette(
        background: .init(hex: 0x2F1679), surface: .init(hex: 0x3A1D84),
        ink: .init(hex: 0xC9B4EC), muted: .init(hex: 0xC9B4EC),
        accent: .init(hex: 0xF472C4), accentPressed: .init(hex: 0xF78ED2), navy: .init(hex: 0xFFB0DF),
        onAccent: .init(hex: 0x24105F), accentSoft: .init(hex: 0xF472C4, alpha: 0.16), setBadge: .init(hex: 0xF472C4, alpha: 0.16),
        border: .init(hex: 0x5A3A9E), borderStrong: .init(hex: 0x8A63C9), divider: .init(hex: 0x4A2C8E),
        chevron: .init(hex: 0xAE95DA), axisLabel: .init(hex: 0xAE95DA), futureDay: .init(hex: 0x7A5FB5),
        rowPressed: .init(hex: 0xFFFFFF, alpha: 0.05), danger: .init(hex: 0xFF8A9A), dangerBorder: .init(hex: 0x8A3A6A),
        up: .init(hex: 0x5EE3A0), focusRing: .init(hex: 0xF472C4, alpha: 0.32),
        // The prototype's rgba(36,16,95,.94) over the gradient's foot, made opaque:
        // see-through, the dark bar lets the lists show through it.
        chartArea: .init(hex: 0xF472C4, alpha: 0.18), tabBar: .init(hex: 0x271162),
        screen: [(.init(hex: 0x2A1470), 0), (.init(hex: 0x341780), 0.55), (.init(hex: 0x55208F), 1)]
    )

    static func of(_ theme: AppTheme) -> Palette {
        switch theme {
        case .blue: .blue
        case .drip: .drip
        }
    }

    /// The screen's background as a style: flat, or Drip's gradient.
    var screenStyle: AnyShapeStyle {
        if screen.count == 1 { return AnyShapeStyle(screen[0].color.color) }
        return AnyShapeStyle(LinearGradient(
            stops: screen.map { .init(color: $0.color.color, location: $0.location) },
            startPoint: .top, endPoint: .bottom
        ))
    }
}

/// The current theme's colours. Each one is a dynamic colour: Blue is the light
/// appearance and Drip the dark one, and the app root sets the colour scheme from
/// the chosen theme, so everything (UIKit bars included) repaints when it changes.
enum Theme {
    static let background = dynamic(\.background)
    static let surface = dynamic(\.surface)
    static let ink = dynamic(\.ink)
    static let muted = dynamic(\.muted)
    static let accent = dynamic(\.accent)
    static let accentPressed = dynamic(\.accentPressed)
    static let navy = dynamic(\.navy)
    static let onAccent = dynamic(\.onAccent)
    static let accentSoft = dynamic(\.accentSoft)
    static let setBadge = dynamic(\.setBadge)
    static let border = dynamic(\.border)
    static let borderStrong = dynamic(\.borderStrong)
    static let divider = dynamic(\.divider)
    static let chevron = dynamic(\.chevron)
    static let axisLabel = dynamic(\.axisLabel)
    static let futureDay = dynamic(\.futureDay)
    static let rowPressed = dynamic(\.rowPressed)
    static let danger = dynamic(\.danger)
    static let dangerBorder = dynamic(\.dangerBorder)
    static let up = dynamic(\.up)
    static let focusRing = dynamic(\.focusRing)
    static let chartArea = dynamic(\.chartArea)
    /// The same faint navy in both themes, as in the prototype.
    static let cardShadow = Color(hex: 0x0A3C64, opacity: 0.06)
    static let chipShadow = Color(hex: 0x0A3C64, opacity: 0.15)
    /// The screen behind everything: flat in Blue, a gradient in Drip.
    static let screen = ScreenStyle()

    static func dynamic(_ token: KeyPath<Palette, Palette.RGBA>) -> Color {
        Color(uiColor: dynamicUIColor(token))
    }

    static func dynamicUIColor(_ token: KeyPath<Palette, Palette.RGBA>) -> UIColor {
        let light = Palette.blue[keyPath: token].uiColor
        let dark = Palette.drip[keyPath: token].uiColor
        return UIColor { $0.userInterfaceStyle == .dark ? dark : light }
    }

    static func colorScheme(for theme: AppTheme) -> ColorScheme {
        theme == .drip ? .dark : .light
    }
}

/// `Theme.screen`: resolves to the palette of the colour scheme it's drawn in.
struct ScreenStyle: ShapeStyle {
    func resolve(in environment: EnvironmentValues) -> AnyShapeStyle {
        (environment.colorScheme == .dark ? Palette.drip : Palette.blue).screenStyle
    }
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
        let accent = Theme.dynamicUIColor(\.accent)

        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        // The top of the screen's colour, so the bar runs into it.
        nav.backgroundColor = UIColor { traits in
            (traits.userInterfaceStyle == .dark ? Palette.drip : Palette.blue).screen[0].color.uiColor
        }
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
        tab.backgroundColor = Theme.dynamicUIColor(\.tabBar)
        tab.shadowColor = Theme.dynamicUIColor(\.border)
        let font = UIFont.sans(10.5, .semibold)
        // The design dims the whole inactive tab to half opacity.
        let dimAccent = UIColor { traits in
            (traits.userInterfaceStyle == .dark ? Palette.drip : Palette.blue).accent.uiColor.withAlphaComponent(0.5)
        }
        let dimMuted = UIColor { traits in
            (traits.userInterfaceStyle == .dark ? Palette.drip : Palette.blue).muted.uiColor.withAlphaComponent(0.5)
        }
        for item in [tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance] {
            item.normal.iconColor = dimAccent
            item.normal.titleTextAttributes = [.font: font, .foregroundColor: dimMuted]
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
