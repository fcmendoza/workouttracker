import SwiftUI

/// The navy-on-pale-blue capsule used for equipment tags and the day total.
struct TagPill: View {
    let text: String
    var font: Font = .sans(11, .semibold)
    var vertical: CGFloat = 2
    var horizontal: CGFloat = 8

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(Theme.navy)
            .padding(.vertical, vertical)
            .padding(.horizontal, horizontal)
            .background(Theme.accentSoft, in: Capsule())
    }
}

/// The small uppercase field and column labels.
struct FieldLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.sans(11, .semibold))
            .tracking(0.4)
            .textCase(.uppercase)
            .foregroundStyle(Theme.muted)
    }
}

/// The light "›" at the end of tappable rows.
struct Chevron: View {
    var size: CGFloat = 22

    var body: some View {
        Text("›")
            .font(.numeric(size, .regular))
            .foregroundStyle(Theme.chevron)
            .accessibilityHidden(true)
    }
}

/// Large screen title, sat just under the navigation bar.
struct ScreenTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.sans(32, .bold))
            .tracking(-0.5)
            .foregroundStyle(Theme.ink)
            .accessibilityAddTraits(.isHeader)
    }
}

extension View {
    /// White, rounded, hairline border; with `shadow`, the design's faint drop shadow.
    func card(radius: CGFloat = 12, shadow: Bool = true) -> some View {
        background(
            RoundedRectangle(cornerRadius: radius)
                .fill(Theme.surface)
                .shadow(color: shadow ? Theme.cardShadow : .clear, radius: 1.5, y: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: radius))
        .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(Theme.border))
    }

    /// A text field's box: hairline border that turns blue with a soft ring when focused.
    func fieldBox(height: CGFloat, radius: CGFloat = 5, focused: Bool, ring: Bool = true) -> some View {
        frame(height: height)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: radius))
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(focused ? Theme.accent : Theme.border)
            )
            .background(
                RoundedRectangle(cornerRadius: radius + 3)
                    .fill(Theme.focusRing)
                    .padding(-3)
                    .opacity(focused && ring ? 1 : 0)
            )
            .animation(.easeOut(duration: 0.12), value: focused)
    }

    /// A "Done" button above the keyboard. The decimal pad has no return key.
    func keyboardDoneButton(_ done: @escaping () -> Void) -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done", action: done)
                    .font(.sans(15, .semibold))
            }
        }
    }

    /// Keeps the bar's back button (it reads the title) but hides the title itself;
    /// each screen draws its own large header.
    func hiddenNavigationTitle(_ title: String) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Color.clear.frame(width: 1, height: 1).accessibilityHidden(true)
                }
            }
    }
}

/// Rows and cards: tinted while pressed, standing in for the design's hover states.
struct PressableRowStyle: ButtonStyle {
    var pressed: ThemeColor = Theme.rowPressed

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
            .background(configuration.isPressed ? AnyShapeStyle(pressed) : AnyShapeStyle(.clear))
    }
}

/// White card whose border darkens while pressed (the day's exercises, the sets).
struct CardButtonStyle: ButtonStyle {
    var shadow = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Theme.surface)
                    .shadow(color: shadow ? Theme.cardShadow : .clear, radius: 1.5, y: 1)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(configuration.isPressed ? Theme.borderStrong : Theme.border)
            )
            .contentShape(RoundedRectangle(cornerRadius: 12))
    }
}

/// The solid blue capsule (Save, Log set). Faded while disabled.
struct PrimaryButtonStyle: ButtonStyle {
    var height: CGFloat = 48
    var fontSize: CGFloat = 15

    func makeBody(configuration: Configuration) -> some View {
        StyledButton(configuration: configuration, height: height, fontSize: fontSize)
    }

    private struct StyledButton: View {
        let configuration: Configuration
        let height: CGFloat
        let fontSize: CGFloat
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.sans(fontSize, .semibold))
                .foregroundStyle(Theme.onAccent)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(configuration.isPressed ? Theme.navy : Theme.accent, in: Capsule())
                .opacity(isEnabled ? 1 : 0.45)
        }
    }
}

/// Measures its content, so a sheet can be exactly as tall as what's in it.
struct FittedSheet<Content: View>: View {
    @ViewBuilder let content: Content
    @State private var height: CGFloat = 300
    @AppStorage(SettingsKey.theme) private var theme = AppTheme.blue

    var body: some View {
        content
            // A sheet that's already up doesn't follow the root's colour scheme,
            // so Settings would stay in the old theme after picking a new one.
            .environment(\.appTheme, theme)
            .preferredColorScheme(Palette.of(theme).colorScheme)
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
            .frame(maxHeight: .infinity, alignment: .top)
            .presentationDetents([.height(height)])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(16)
            .presentationBackground(Theme.surface)
    }
}
