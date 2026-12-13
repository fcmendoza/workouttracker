import SwiftUI
import UIKit

/// One theme's colours, named after the prototype's CSS variables (`--ac`, `--bg`…).
/// Blue's are the original design's, Drip's v7's `TH_NEON`, and Dark's and
/// Drip Alt's v8's `TH_DARK` and `TH_DRIP2`.
struct Palette {
    struct RGBA {
        var hex: UInt32
        var alpha: Double = 1

        var color: Color { Color(hex: hex, opacity: alpha) }
        var uiColor: UIColor { UIColor(hex: hex, alpha: alpha) }
    }

    /// One of Drip Alt's glows: CSS's `radial-gradient(rx ry at x y, color, transparent)`,
    /// with the radii and centre as fractions of the screen.
    struct Glow {
        var radius: CGSize
        var center: UnitPoint
        var color: RGBA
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
    /// --bar, made opaque over the foot of the screen: see-through, a dark bar
    /// lets the lists show through it.
    var tabBar: RGBA
    /// --scr: the screen, top to bottom. One stop for a flat colour.
    var screen: [(color: RGBA, location: Double)]
    /// Radial glows over `screen`, bottom one first.
    var glows: [Glow] = []

    /// Light text and bars (the status bar, the keyboard) for every theme but Blue.
    var colorScheme: ColorScheme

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
        screen: [(.init(hex: 0xF3F6FA), 0)],
        colorScheme: .light
    )

    static let dark = Palette(
        background: .init(hex: 0x16253A), surface: .init(hex: 0x172638),
        ink: .init(hex: 0xE6EEF7), muted: .init(hex: 0x9DB0C4),
        accent: .init(hex: 0x4DA3F0), accentPressed: .init(hex: 0x6DB5F4), navy: .init(hex: 0xA9D3FA),
        onAccent: .init(hex: 0x0A1A2B), accentSoft: .init(hex: 0x4DA3F0, alpha: 0.16), setBadge: .init(hex: 0x4DA3F0, alpha: 0.16),
        border: .init(hex: 0x2A3E57), borderStrong: .init(hex: 0x4A6585), divider: .init(hex: 0x22344A),
        chevron: .init(hex: 0x7F93A8), axisLabel: .init(hex: 0x7F93A8), futureDay: .init(hex: 0x3E5168),
        rowPressed: .init(hex: 0xFFFFFF, alpha: 0.04), danger: .init(hex: 0xFF7B7B), dangerBorder: .init(hex: 0x6B2F35),
        up: .init(hex: 0x4CC98A), focusRing: .init(hex: 0x4DA3F0, alpha: 0.3),
        // rgba(16,27,42,.94) over #0E1826.
        chartArea: .init(hex: 0x4DA3F0, alpha: 0.14), tabBar: .init(hex: 0x101B2A),
        screen: [(.init(hex: 0x0E1826), 0)],
        colorScheme: .dark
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
        // rgba(36,16,95,.94) over #55208F.
        chartArea: .init(hex: 0xF472C4, alpha: 0.18), tabBar: .init(hex: 0x271162),
        screen: [(.init(hex: 0x2A1470), 0), (.init(hex: 0x341780), 0.55), (.init(hex: 0x55208F), 1)],
        colorScheme: .dark
    )

    /// Drip on the prototype's lock-screen background (`DRIP_BG`): deep violet,
    /// magenta glows at the left and right edges and a darker pool in the middle.
    static let dripAlt: Palette = {
        var palette = drip
        palette.screen = [
            (.init(hex: 0x43147C), 0), (.init(hex: 0x48157C), 0.14), (.init(hex: 0x42137A), 0.32),
            (.init(hex: 0x3A0F76), 0.55), (.init(hex: 0x3C137B), 0.85), (.init(hex: 0x3C137B), 1),
        ]
        palette.glows = [
            Glow(radius: CGSize(width: 0.70, height: 0.26), center: UnitPoint(x: 0.5, y: 0.54), color: .init(hex: 0x2C0068, alpha: 0.75)),
            Glow(radius: CGSize(width: 0.45, height: 0.22), center: UnitPoint(x: 1, y: 0.92), color: .init(hex: 0x601882, alpha: 0.6)),
            Glow(radius: CGSize(width: 0.50, height: 0.32), center: UnitPoint(x: 1, y: 0.74), color: .init(hex: 0x6C1A86, alpha: 0.8)),
            Glow(radius: CGSize(width: 0.55, height: 0.30), center: UnitPoint(x: 0, y: 0.54), color: .init(hex: 0x6E1880, alpha: 0.85)),
        ]
        // rgba(52,12,110,.92) over #3C137B.
        palette.tabBar = .init(hex: 0x350D6F)
        return palette
    }()

    /// `ThemeColor.clear`.
    var clear: RGBA { RGBA(hex: 0, alpha: 0) }

    static func of(_ theme: AppTheme) -> Palette {
        switch theme {
        case .blue: .blue
        case .dark: .dark
        case .drip: .drip
        case .dripAlt: .dripAlt
        }
    }

    /// The screen's colour or gradient, without the glows.
    var screenStyle: AnyShapeStyle {
        if screen.count == 1 { return AnyShapeStyle(screen[0].color.color) }
        return AnyShapeStyle(LinearGradient(
            stops: screen.map { .init(color: $0.color.color, location: $0.location) },
            startPoint: .top, endPoint: .bottom
        ))
    }
}

extension EnvironmentValues {
    /// The theme picked in Settings, set at the app's root (and again in sheets).
    @Entry var appTheme: AppTheme = .blue
}

/// The current theme's colours. Each one is a style that looks the theme up in
/// the environment where it's drawn, so everything repaints when it changes.
enum Theme {
    static let background = ThemeColor(\.background)
    static let surface = ThemeColor(\.surface)
    static let ink = ThemeColor(\.ink)
    static let muted = ThemeColor(\.muted)
    static let accent = ThemeColor(\.accent)
    static let accentPressed = ThemeColor(\.accentPressed)
    static let navy = ThemeColor(\.navy)
    static let onAccent = ThemeColor(\.onAccent)
    static let accentSoft = ThemeColor(\.accentSoft)
    static let setBadge = ThemeColor(\.setBadge)
    static let border = ThemeColor(\.border)
    static let borderStrong = ThemeColor(\.borderStrong)
    static let divider = ThemeColor(\.divider)
    static let chevron = ThemeColor(\.chevron)
    static let axisLabel = ThemeColor(\.axisLabel)
    static let futureDay = ThemeColor(\.futureDay)
    static let rowPressed = ThemeColor(\.rowPressed)
    static let danger = ThemeColor(\.danger)
    static let dangerBorder = ThemeColor(\.dangerBorder)
    static let up = ThemeColor(\.up)
    static let focusRing = ThemeColor(\.focusRing)
    static let chartArea = ThemeColor(\.chartArea)
    /// The same faint navy in every theme, as in the prototype.
    static let cardShadow = Color(hex: 0x0A3C64, opacity: 0.06)
    static let chipShadow = Color(hex: 0x0A3C64, opacity: 0.15)
}

/// One of `Theme`'s colours, resolved against the theme in the environment.
struct ThemeColor: ShapeStyle {
    // Key paths to a struct's stored properties are never mutated.
    nonisolated(unsafe) let token: KeyPath<Palette, Palette.RGBA>

    init(_ token: KeyPath<Palette, Palette.RGBA>) {
        self.token = token
    }

    /// So `selected ? Theme.accent : .clear` still reads as it did with `Color`.
    static let clear = ThemeColor(\.clear)

    func resolve(in environment: EnvironmentValues) -> Color {
        Palette.of(environment.appTheme)[keyPath: token].color
    }
}

/// Like `Color`, a theme colour is also a view that fills its frame (dividers, bars).
extension ThemeColor: View {
    var body: some View {
        Rectangle().fill(self)
    }
}

/// A theme's screen: its colour or gradient, plus Drip Alt's glows.
struct ScreenBackground: View {
    var palette: Palette?
    @Environment(\.appTheme) private var theme

    var body: some View {
        let palette = palette ?? Palette.of(theme)
        Rectangle()
            .fill(palette.screenStyle)
            .overlay {
                if !palette.glows.isEmpty {
                    Canvas { context, size in
                        for glow in palette.glows {
                            var layer = context
                            layer.translateBy(x: glow.center.x * size.width, y: glow.center.y * size.height)
                            layer.scaleBy(x: glow.radius.width * size.width, y: glow.radius.height * size.height)
                            let color = glow.color.color
                            layer.fill(
                                Path(CGRect(x: -1, y: -1, width: 2, height: 2)),
                                with: .radialGradient(Gradient(colors: [color, color.opacity(0)]),
                                                      center: .zero, startRadius: 0, endRadius: 1)
                            )
                        }
                    }
                }
            }
    }
}

extension View {
    /// The current theme's screen behind this view, out to the screen's edges.
    func screenBackground() -> some View {
        background { ScreenBackground().ignoresSafeArea() }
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

/// The navigation and tab bars, styled as in the design. UIKit draws them, so
/// they're given the theme's plain colours: through the appearance proxies for
/// bars made later, and directly to the ones already up.
enum Appearance {
    static func apply(_ theme: AppTheme) {
        let palette = Palette.of(theme)
        let accent = palette.accent.uiColor

        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        // The top of the screen's colour, so the bar runs into it.
        nav.backgroundColor = palette.screen[0].color.uiColor
        nav.shadowColor = .clear
        let back = backArrow()
        nav.setBackIndicatorImage(back, transitionMaskImage: back)
        let button = UIBarButtonItemAppearance(style: .plain)
        button.normal.titleTextAttributes = [.font: UIFont.sans(15, .semibold), .foregroundColor: accent]
        nav.backButtonAppearance = button
        nav.buttonAppearance = button
        nav.doneButtonAppearance = button

        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = palette.tabBar.uiColor
        tab.shadowColor = palette.border.uiColor
        let font = UIFont.sans(10.5, .semibold)
        // The design dims the whole inactive tab to half opacity.
        let dimAccent = accent.withAlphaComponent(0.5)
        let dimMuted = palette.muted.uiColor.withAlphaComponent(0.5)
        for item in [tab.stackedLayoutAppearance, tab.inlineLayoutAppearance, tab.compactInlineLayoutAppearance] {
            item.normal.iconColor = dimAccent
            item.normal.titleTextAttributes = [.font: font, .foregroundColor: dimMuted]
            item.selected.iconColor = accent
            item.selected.titleTextAttributes = [.font: font, .foregroundColor: accent]
        }

        func styleNav(_ bar: UINavigationBar) {
            bar.standardAppearance = nav
            bar.compactAppearance = nav
            bar.scrollEdgeAppearance = nav
            bar.tintColor = accent
        }
        func styleTab(_ bar: UITabBar) {
            bar.standardAppearance = tab
            bar.scrollEdgeAppearance = tab
        }
        styleNav(UINavigationBar.appearance())
        styleTab(UITabBar.appearance())

        // The bars already made, including ones in tabs that aren't showing.
        func visitController(_ controller: UIViewController) {
            if let navigation = controller as? UINavigationController { styleNav(navigation.navigationBar) }
            if let tabs = controller as? UITabBarController {
                styleTab(tabs.tabBar)
                tabs.viewControllers?.forEach(visitController)
            }
            controller.children.forEach(visitController)
            if let presented = controller.presentedViewController { visitController(presented) }
        }
        func visitView(_ view: UIView) {
            if let bar = view as? UINavigationBar { styleNav(bar) }
            if let bar = view as? UITabBar { styleTab(bar) }
            view.subviews.forEach(visitView)
        }
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for window in scene.windows {
                window.rootViewController.map(visitController)
                visitView(window)
            }
        }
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
