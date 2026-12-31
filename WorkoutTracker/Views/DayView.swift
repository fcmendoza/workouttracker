import SwiftUI

/// One workout day: Today, or a past day opened from History, Progress or
/// the date picker. ‹ and › go to the day before or after.
struct DayView: View {
    @Environment(WorkoutStore.self) private var store
    /// The day the screen opened on: Today for the Today tab, else the route's.
    let home: String
    /// The day on screen, once ‹ ›, ‹ Today or the date picker has moved off `home`.
    @Binding var shown: String?
    @Binding var path: [Route]
    /// The Today tab's first screen, which offers "‹ Today" when it's on another day.
    let isTodayRoot: Bool

    @State private var editing = false
    @State private var addingExercise = false
    @State private var pickingDate = false
    @State private var showingSettings = false
    @AppStorage(SettingsKey.dayStep) private var dayStep = DayStep.everyDay
    @FocusState private var noteFocused: Bool

    /// The edge the next day slides in from: trailing for ›, leading for ‹.
    @State private var stepEdge = Edge.trailing
    /// When a finger last moved sideways, so the card or button it lifts off
    /// doesn't also take it as a tap. A box, so updating it doesn't redraw.
    @State private var lastSwipe = SwipeClock()
    private var swiping: Bool { Date.now.timeIntervalSince(lastSwipe.time) < 0.3 }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var date: String { shown ?? home }
    private var isToday: Bool { date == store.today }

    var body: some View {
        let day = store.day(date)
        VStack(spacing: 0) {
            header(day)
            // Keyed by date, so ‹ › slide the old day out while the new one
            // slides in, in one motion like a navigation push.
            ZStack {
                dayList(day)
                    .id(date)
                    .transition(stepTransition)
            }
        }
        .contentShape(Rectangle())
        .simultaneousGesture(daySwipe)
        .screenBackground()
        .hiddenNavigationTitle(isToday ? "Today" : DayKey.short(date))
        .toolbar {
            if isTodayRoot && !isToday {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        show(store.today)
                    } label: {
                        HStack(spacing: 4) {
                            Image("IconBack").resizable().frame(width: 20, height: 20)
                            Text("Today").font(.sans(15, .semibold))
                        }
                        // Lines the arrow up with the system back button's.
                        .padding(.leading, -8)
                    }
                    .accessibilityLabel("Back to Today")
                    .accessibilityIdentifier("jump-today")
                }
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                if !day.entries.isEmpty {
                    Button(editing ? "Done" : "Edit") {
                        withAnimation(.snappy) { editing.toggle() }
                    }
                    .font(.sans(15, .semibold))
                    .accessibilityIdentifier("edit-button")
                }
                Button {
                    editing = false
                    noteFocused = false
                    showingSettings = true
                } label: {
                    Image("IconSettings").resizable().frame(width: 22, height: 22)
                }
                .accessibilityLabel("Settings")
                .accessibilityIdentifier("settings-button")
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
        .sheet(isPresented: $showingSettings) {
            SettingsSheet()
        }
        .onDisappear { editing = false }
    }

    private func dayList(_ day: WorkoutDay) -> some View {
        ScrollView {
            VStack(spacing: 10) {
                if !day.entries.isEmpty {
                    TagPill(text: Summary.day(day), font: .numeric(12, .semibold), vertical: 5, horizontal: 11)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("day-total")
                }
                ForEach(Array(day.entries.enumerated()), id: \.element.id) { index, entry in
                    EntryRow(
                        entry: entry,
                        editing: editing,
                        isFirst: index == 0,
                        isLast: index == day.entries.count - 1,
                        open: { if !swiping { path.append(.exercise(day: date, entry: entry.id)) } },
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
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    /// The title and date slide with the day; the ‹ › buttons beside them stay put.
    private func header(_ day: WorkoutDay) -> some View {
        HStack(alignment: .bottom, spacing: 12) {
            ZStack(alignment: .leading) {
                VStack(alignment: .leading, spacing: 2) {
                    ScreenTitle(text: isToday ? "Today" : DayKey.weekdayLong[DayKey.weekday(date)])
                    dateButton(isToday ? "\(DayKey.weekdayLong[DayKey.weekday(date)]), \(DayKey.full(date))" : DayKey.full(date))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .id(date)
                .transition(stepTransition)
            }
            // Keeps the sliding title from passing under the buttons.
            .clipped()
            HStack(spacing: 8) {
                dayButton(by: -1)
                dayButton(by: 1)
            }
            .padding(.bottom, 2)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 4)
    }

    /// ‹ or ›. Faded and off when there's no day that way (after today, or
    /// before the first workout when they go to workout days only).
    private func dayButton(by offset: Int) -> some View {
        let target = store.neighbor(of: date, by: offset, step: dayStep)
        let earlier = offset < 0
        return Button {
            step(by: offset)
        } label: {
            Text(earlier ? "\u{2039}" : "\u{203A}")
        }
        .buttonStyle(DayStepButtonStyle())
        .disabled(target == nil)
        .opacity(target == nil ? 0.35 : 1)
        .accessibilityLabel(
            target.map { "\(earlier ? "Previous" : "Next") day, \(DayKey.short($0))" }
                ?? (earlier ? "No earlier day" : "No later day")
        )
        .accessibilityIdentifier(earlier ? "previous-day" : "next-day")
    }

    /// The date under the title opens the date picker.
    private func dateButton(_ text: String) -> some View {
        Button {
            guard !swiping else { return }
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

    private func go(to picked: String) {
        pickingDate = false
        show(picked)
    }

    /// Changes the day on screen in place, as the prototype does, so the back
    /// button keeps going where it went before.
    private func show(_ day: String) {
        editing = false
        noteFocused = false
        shown = day == home ? nil : day
    }

    // MARK: Changing day

    /// Slides the old day out and the new one in together, like a push.
    private func step(by offset: Int) {
        guard let next = store.neighbor(of: date, by: offset, step: dayStep) else { return }
        stepEdge = offset > 0 ? .trailing : .leading
        // A turn later, so the outgoing day has picked up the new direction
        // before it's removed (a removed view keeps its last transition).
        DispatchQueue.main.async {
            withAnimation(.smooth(duration: 0.32)) { show(next) }
        }
    }

    /// A sideways swipe does what ‹ › do: right for the day before, left for
    /// the day after.
    private var daySwipe: some Gesture {
        DragGesture(minimumDistance: 20, coordinateSpace: .global)
            .onChanged { value in
                if isSideways(value) { lastSwipe.time = .now }
            }
            .onEnded { value in
                let dx = value.translation.width
                guard isSideways(value), abs(dx) > 50 || abs(value.predictedEndTranslation.width) > 150 else { return }
                step(by: dx < 0 ? 1 : -1)
            }
    }

    private func isSideways(_ value: DragGesture.Value) -> Bool {
        // A day pushed from History or Progress leaves its left edge to the back swipe.
        (isTodayRoot || value.startLocation.x > 24) && abs(value.translation.width) > abs(value.translation.height) * 1.5
    }

    private var stepTransition: AnyTransition {
        reduceMotion ? .opacity : .push(from: stepEdge)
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
            guard !swiping else { return }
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
                        .background(Palette.blue.danger.color, in: Circle())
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
                        if !entry.quotedNote.isEmpty {
                            // One line, like the prototype's; the whole note is on the exercise.
                            Text("\u{201C}\(entry.quotedNote)\u{201D}")
                                .font(.sans(12, .italic))
                                .foregroundStyle(Theme.muted)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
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

private final class SwipeClock {
    var time = Date.distantPast
}

private struct DashedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(Capsule().fill(configuration.isPressed ? AnyShapeStyle(Theme.accentSoft) : AnyShapeStyle(.clear)))
    }
}

/// The 40 pt round ‹ › buttons beside the day's title.
private struct DayStepButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.numeric(20, .semibold))
            .foregroundStyle(Theme.accent)
            .frame(width: 40, height: 40)
            .background(configuration.isPressed ? Theme.accentSoft : Theme.surface, in: Circle())
            .overlay(Circle().strokeBorder(configuration.isPressed ? Theme.borderStrong : Theme.border))
            .contentShape(Circle())
    }
}

