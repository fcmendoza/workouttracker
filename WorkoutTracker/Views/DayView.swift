import SwiftUI

/// One workout day: Today, or a past day opened from History or the date picker.
struct DayView: View {
    @Environment(WorkoutStore.self) private var store
    let date: String
    @Binding var path: [Route]
    /// In the Today tab, whose first screen is already Today.
    let inTodayTab: Bool

    @State private var editing = false
    @State private var addingExercise = false
    @State private var pickingDate = false
    @FocusState private var noteFocused: Bool

    private var isToday: Bool { date == store.today }

    var body: some View {
        let day = store.day(date)
        VStack(spacing: 0) {
            header(day)
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(Array(day.entries.enumerated()), id: \.element.id) { index, entry in
                        EntryRow(
                            entry: entry,
                            editing: editing,
                            isFirst: index == 0,
                            isLast: index == day.entries.count - 1,
                            open: { path.append(.exercise(day: date, entry: entry.id)) },
                            remove: { remove(entry, from: day) },
                            move: { offset in
                                withAnimation(.snappy) { store.moveEntry(entry.id, by: offset, on: date) }
                            }
                        )
                    }
                    if day.entries.isEmpty {
                        emptyState
                    }
                    addButton
                    notes(day)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 20)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Theme.background)
        .hiddenNavigationTitle(isToday ? "Today" : DayKey.short(date))
        .toolbar {
            if !day.entries.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(editing ? "Done" : "Edit") {
                        withAnimation(.snappy) { editing.toggle() }
                    }
                    .font(.sans(15, .semibold))
                    .accessibilityIdentifier("edit-button")
                }
            }
        }
        .keyboardDoneButton { noteFocused = false }
        .sheet(isPresented: $addingExercise) {
            AddExerciseSheet(date: date) { entryID in
                addingExercise = false
                path.append(.exercise(day: date, entry: entryID))
            }
        }
        .sheet(isPresented: $pickingDate) {
            DatePickerSheet(title: "Go to date", selected: date, startingAt: date, onPick: go)
        }
        .onDisappear { editing = false }
    }

    private func header(_ day: WorkoutDay) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            ScreenTitle(text: isToday ? "Today" : DayKey.weekdayLong[DayKey.weekday(date)])
            dateButton(isToday ? "\(DayKey.weekdayLong[DayKey.weekday(date)]), \(DayKey.full(date))" : DayKey.full(date))
            if !day.entries.isEmpty {
                TagPill(text: Summary.day(day), font: .numeric(12, .semibold), vertical: 5, horizontal: 11)
                    .padding(.top, 8)
                    .accessibilityIdentifier("day-total")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }

    /// The date under the title opens the date picker.
    private func dateButton(_ text: String) -> some View {
        Button {
            editing = false
            noteFocused = false
            pickingDate = true
        } label: {
            HStack(spacing: 4) {
                Text(text)
                    .font(.sans(14))
                    .foregroundStyle(Theme.muted)
                Text("\u{25BE}")
                    .font(.numeric(11, .semibold))
                    .foregroundStyle(Theme.accent)
            }
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(text)
        .accessibilityHint("Change date")
        .accessibilityIdentifier("change-date")
    }

    /// Swaps this day for the picked one. In the Today tab, picking Today goes
    /// back to the first screen, and any other day is pushed on it, so the back
    /// button reads "Today".
    private func go(to picked: String) {
        pickingDate = false
        guard picked != date else { return }
        if path.last == .day(date) { path.removeLast() }
        if !(inTodayTab && path.isEmpty && picked == store.today) {
            path.append(.day(picked))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 6) {
            Text("No exercises yet")
                .font(.sans(16, .semibold))
                .foregroundStyle(Theme.ink)
            Text("Add the first exercise for this day.")
                .font(.sans(14))
                .foregroundStyle(Theme.muted)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .padding(.horizontal, 20)
    }

    private var addButton: some View {
        Button {
            editing = false
            addingExercise = true
        } label: {
            HStack(spacing: 6) {
                Image("IconAdd").resizable().frame(width: 20, height: 20)
                Text("Add exercise").font(.sans(15, .semibold))
            }
            .foregroundStyle(Theme.accent)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                Capsule().strokeBorder(Theme.borderStrong, style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            )
            .contentShape(Capsule())
        }
        .buttonStyle(DashedButtonStyle())
        .padding(.top, 4)
        .accessibilityIdentifier("add-exercise")
    }

    private func notes(_ day: WorkoutDay) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            FieldLabel(text: "Day notes").padding(.leading, 4)
            TextField(
                "How did it feel? Sleep, energy, anything else",
                text: Binding(get: { store.day(date).note }, set: { store.setNote($0, on: date) }),
                axis: .vertical
            )
            .lineLimit(3...)
            .font(.sans(14))
            .lineSpacing(2)
            .foregroundStyle(Theme.ink)
            .focused($noteFocused)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(noteFocused ? Theme.accent : Theme.border))
            .background(
                RoundedRectangle(cornerRadius: 15).fill(Theme.focusRing).padding(-3).opacity(noteFocused ? 1 : 0)
            )
            .accessibilityIdentifier("day-note")
        }
        .padding(.top, 10)
    }

    private func remove(_ entry: Entry, from day: WorkoutDay) {
        withAnimation(.snappy) {
            store.removeEntry(entry.id, on: date)
            if day.entries.count <= 1 { editing = false }
        }
    }
}

/// An exercise card. In edit mode it gains a remove button and up/down arrows.
private struct EntryRow: View {
    let entry: Entry
    let editing: Bool
    let isFirst: Bool
    let isLast: Bool
    let open: () -> Void
    let remove: () -> Void
    let move: (Int) -> Void

    var body: some View {
        HStack(spacing: 10) {
            if editing {
                Button(action: remove) {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(Theme.danger, in: Circle())
                }
                .accessibilityLabel("Remove \(entry.exercise.name)")
                .accessibilityIdentifier("remove-\(entry.exercise.rawValue)")
                .transition(.move(edge: .leading).combined(with: .opacity))
            }

            Button(action: { if !editing { open() } }) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text(entry.exercise.name)
                                .font(.sans(16, .semibold))
                                .foregroundStyle(Theme.ink)
                            TagPill(text: entry.exercise.tag)
                        }
                        Text(Summary.entry(entry))
                            .font(.numeric(15, .medium))
                            .tracking(0.1)
                            .foregroundStyle(Theme.ink)
                        Text(entry.sets.isEmpty ? "Tap to log sets" : Summary.counts(sets: entry.sets.count, reps: entry.totalReps))
                            .font(.sans(12))
                            .foregroundStyle(Theme.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if !editing {
                        Chevron(size: 24)
                    }
                }
                .padding(.vertical, 14)
                .padding(.horizontal, 16)
            }
            .buttonStyle(CardButtonStyle())
            .accessibilityIdentifier("entry-\(entry.exercise.rawValue)")

            if editing {
                VStack(spacing: 4) {
                    arrow("arrowtriangle.up.fill", label: "Move up", disabled: isFirst) { move(-1) }
                    arrow("arrowtriangle.down.fill", label: "Move down", disabled: isLast) { move(1) }
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
    }

    private func arrow(_ symbol: String, label: String, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 10))
                .foregroundStyle(Theme.accent)
                .frame(width: 32, height: 32)
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Theme.border))
        }
        .disabled(disabled)
        .opacity(disabled ? 0.4 : 1)
        .accessibilityLabel("\(label): \(entry.exercise.name)")
    }
}

private struct DashedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(Capsule().fill(configuration.isPressed ? Theme.accentSoft : .clear))
    }
}
