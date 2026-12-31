import SwiftUI

/// Every day with exercises, newest first. Tapping one opens it, and
/// "Log past workout" opens any other day.
struct HistoryView: View {
    @Environment(WorkoutStore.self) private var store
    @Binding var path: [Route]

    @State private var pickingDate = false

    var body: some View {
        let days = store.loggedDays
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                ScreenTitle(text: "History")
                Spacer(minLength: 0)
                logPastButton
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
            ScrollView {
                if days.isEmpty {
                    Text("Workouts you log show up here.")
                        .font(.sans(14))
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 48)
                } else {
                    VStack(spacing: 0) {
                        ForEach(days) { day in
                            NavigationLink(value: Route.day(day.date)) {
                                row(day)
                            }
                            .buttonStyle(PressableRowStyle())
                            .overlay(alignment: .bottom) {
                                if day.id != days.last?.id { Theme.divider.frame(height: 1) }
                            }
                            .accessibilityIdentifier("history-\(day.date)")
                        }
                    }
                    .card()
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .screenBackground()
        .hiddenNavigationTitle("History")
        .sheet(isPresented: $pickingDate) {
            DatePickerSheet(title: "Log past workout", selected: nil, startingAt: store.today) { picked in
                pickingDate = false
                path.append(.day(picked))
            }
        }
    }

    private var logPastButton: some View {
        Button {
            pickingDate = true
        } label: {
            HStack(spacing: 4) {
                Image("IconAdd").resizable().frame(width: 18, height: 18)
                Text("Log past workout").font(.sans(13, .semibold))
            }
            .foregroundStyle(Theme.accent)
            .padding(.horizontal, 14)
            .frame(height: 36)
            .fixedSize()
            .contentShape(Capsule())
        }
        .buttonStyle(OutlinePillStyle())
        .accessibilityIdentifier("log-past-workout")
    }

    private func row(_ day: WorkoutDay) -> some View {
        HStack(spacing: 14) {
            VStack(spacing: 0) {
                Text(DayKey.weekdayShort[DayKey.weekday(day.date)])
                    .font(.sans(11, .semibold))
                    .tracking(0.4)
                    .textCase(.uppercase)
                    .foregroundStyle(Theme.muted)
                Text(DayKey.monthDay(day.date))
                    .font(.numeric(20, .bold))
                    .foregroundStyle(Theme.navy)
                    .lineLimit(1)
                    .fixedSize()
            }
            .frame(width: 46)
            VStack(alignment: .leading, spacing: 3) {
                ForEach(day.entries) { entry in
                    let name = Text(entry.exercise.name)
                        .font(.sans(14, .semibold))
                        .foregroundStyle(Theme.ink)
                    let summary = Text(Summary.entry(entry))
                        .font(.numeric(13, .medium))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                        .fixedSize()
                    // The name and sets on one line when they fit; otherwise the
                    // sets drop to the next line, so a long name ("Hip Abduction
                    // Crunch") isn't squeezed into a column and broken mid-word.
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            name.lineLimit(1).fixedSize()
                                .frame(maxWidth: .infinity, alignment: .leading)
                            summary
                        }
                        VStack(alignment: .leading, spacing: 1) {
                            name.multilineTextAlignment(.leading)
                            summary.frame(maxWidth: .infinity, alignment: .trailing)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Chevron()
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .accessibilityElement(children: .combine)
    }
}

/// White capsule with a blue-grey outline, pale blue while pressed.
private struct OutlinePillStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Theme.accentSoft : Theme.surface, in: Capsule())
            .overlay(Capsule().strokeBorder(Theme.borderStrong))
    }
}
