import SwiftUI

/// Pick an exercise for the day. One already in the workout gets a check, and
/// picking it opens it rather than adding it twice.
struct AddExerciseSheet: View {
    @Environment(WorkoutStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let date: String
    let onPick: (String) -> Void

    @State private var listHeight: CGFloat = 0

    var body: some View {
        let day = store.day(date)
        FittedSheet {
            VStack(spacing: 14) {
                SheetHeader(title: "Add exercise") { dismiss() }
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(Exercise.allCases) { exercise in
                            option(exercise, inDay: day.entries.contains { $0.exercise == exercise })
                        }
                    }
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { listHeight = $0 }
                }
                .scrollBounceBehavior(.basedOnSize)
                .frame(height: min(listHeight, 560))
                .card(shadow: false)
            }
            .padding(.horizontal, 20)
            .padding(.top, 29)
            .padding(.bottom, 12)
        }
    }

    private func option(_ exercise: Exercise, inDay: Bool) -> some View {
        Button {
            onPick(store.addEntry(exercise, on: date))
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(exercise.name)
                            .font(.sans(15, .semibold))
                            .foregroundStyle(Theme.ink)
                        TagPill(text: exercise.tag)
                    }
                    Text(lastLine(exercise, inDay: inDay))
                        .font(.sans(12))
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(inDay ? "IconCheck" : "IconAdd")
                    .resizable()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(Theme.accent)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
        }
        .buttonStyle(PressableRowStyle())
        .overlay(alignment: .bottom) {
            if exercise != Exercise.allCases.last { Theme.divider.frame(height: 1) }
        }
        .accessibilityIdentifier("add-option-\(exercise.rawValue)")
        .accessibilityAddTraits(inDay ? .isSelected : [])
    }

    private func lastLine(_ exercise: Exercise, inDay: Bool) -> String {
        if inDay { return "Already in this workout" }
        guard let last = store.lastSession(of: exercise, before: date) else { return "Not logged yet" }
        return "Last: \(DayKey.short(last.date)) — \(Summary.entry(last.entry))"
    }
}

/// Edit one set's reps, weight and note, or delete it.
struct SetSheet: View {
    @Environment(\.dismiss) private var dismiss
    let number: Int
    let exercise: Exercise
    let onSave: (WorkoutSet) -> Void
    let onDelete: () -> Void

    @State private var draft: WorkoutSet
    @FocusState private var focus: Field?

    private enum Field { case reps, lb, note }

    init(number: Int, exercise: Exercise, set: WorkoutSet, onSave: @escaping (WorkoutSet) -> Void, onDelete: @escaping () -> Void) {
        self.number = number
        self.exercise = exercise
        self.onSave = onSave
        self.onDelete = onDelete
        _draft = State(initialValue: set)
    }

    var body: some View {
        FittedSheet {
            VStack(spacing: 14) {
                SheetHeader(title: "Set \(number)") { dismiss() }
                HStack(spacing: 12) {
                    labeled("Reps") {
                        TextField("", text: $draft.reps)
                            .keyboardType(.decimalPad)
                            .font(.numeric(20, .bold))
                            .focused($focus, equals: .reps)
                            .padding(.horizontal, 12)
                            .fieldBox(height: 48, focused: focus == .reps, ring: false)
                            .accessibilityIdentifier("sheet-reps")
                    }
                    labeled(exercise.weightHeader) {
                        TextField(exercise.weightPlaceholder, text: $draft.lb)
                            .keyboardType(.decimalPad)
                            .font(.numeric(20, .bold))
                            .focused($focus, equals: .lb)
                            .padding(.horizontal, 12)
                            .fieldBox(height: 48, focused: focus == .lb, ring: false)
                            .accessibilityIdentifier("sheet-lb")
                    }
                }
                labeled("Note") {
                    TextField("e.g. Extra set after 1 hour", text: $draft.note)
                        .font(.sans(15))
                        .focused($focus, equals: .note)
                        .submitLabel(.done)
                        .padding(.horizontal, 12)
                        .fieldBox(height: 44, focused: focus == .note, ring: false)
                        .accessibilityIdentifier("sheet-note")
                }
                HStack(spacing: 10) {
                    Button(action: onDelete) {
                        Text("Delete")
                            .font(.sans(15, .semibold))
                            .foregroundStyle(Theme.danger)
                            .padding(.horizontal, 20)
                            .frame(height: 48)
                            .background(Theme.surface, in: Capsule())
                            .overlay(Capsule().strokeBorder(Theme.dangerBorder))
                    }
                    .accessibilityIdentifier("sheet-delete")
                    Button("Save") { onSave(draft) }
                        .buttonStyle(PrimaryButtonStyle())
                        .accessibilityIdentifier("sheet-save")
                }
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 20)
            .padding(.top, 29)
            .padding(.bottom, 12)
        }
        .keyboardDoneButton { focus = nil }
    }

    private func labeled(_ label: String, @ViewBuilder field: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            FieldLabel(text: label)
            field()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A month calendar for going to a day ("Go to date") or starting one
/// ("Log past workout"). Days with a workout get a dot; future days are off.
struct DatePickerSheet: View {
    @Environment(WorkoutStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let title: String
    /// The day being shown, filled in blue. nil from History.
    let selected: String?
    let onPick: (String) -> Void

    @State private var month: CalendarMonth

    init(title: String, selected: String?, startingAt start: String, onPick: @escaping (String) -> Void) {
        self.title = title
        self.selected = selected
        self.onPick = onPick
        _month = State(initialValue: CalendarMonth(containing: start))
    }

    private static let weekdays = ["S", "M", "T", "W", "T", "F", "S"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        let today = store.today
        let logged = Set(store.loggedDays.map(\.date))
        let atLatest = month == CalendarMonth(containing: today)
        let days = month.days
        FittedSheet {
            VStack(spacing: 14) {
                SheetHeader(title: title) { dismiss() }
                HStack {
                    monthButton("\u{2039}", label: "Previous month", id: "cal-prev") { month = month.shifted(by: -1) }
                    Spacer()
                    Text(month.title)
                        .font(.sans(16, .semibold))
                        .foregroundStyle(Theme.ink)
                        .accessibilityIdentifier("cal-title")
                    Spacer()
                    monthButton("\u{203A}", label: "Next month", id: "cal-next") { month = month.shifted(by: 1) }
                        .disabled(atLatest)
                        .opacity(atLatest ? 0.35 : 1)
                }
                LazyVGrid(columns: columns, spacing: 4) {
                    ForEach(Self.weekdays.indices, id: \.self) { index in
                        Text(Self.weekdays[index])
                            .font(.sans(11, .semibold))
                            .foregroundStyle(Theme.axisLabel)
                            .padding(.vertical, 2)
                            .accessibilityHidden(true)
                    }
                    ForEach(0..<month.leadingBlanks, id: \.self) { _ in
                        Color.clear.frame(height: 44)
                    }
                    ForEach(days, id: \.self) { key in
                        cell(key, today: today, logged: logged.contains(key))
                    }
                    // Six rows every month, so the sheet keeps its height.
                    ForEach(0..<(42 - month.leadingBlanks - days.count), id: \.self) { _ in
                        Color.clear.frame(height: 44)
                    }
                }
                HStack(spacing: 14) {
                    HStack(spacing: 6) {
                        Circle().fill(Theme.accent).frame(width: 6, height: 6)
                        Text("Has a workout")
                    }
                    Text("Future dates are disabled")
                    Spacer(minLength: 0)
                }
                .font(.sans(12))
                .foregroundStyle(Theme.muted)
                .accessibilityHidden(true)
            }
            .padding(.horizontal, 20)
            .padding(.top, 29)
            .padding(.bottom, 12)
        }
    }

    private func cell(_ key: String, today: String, logged: Bool) -> some View {
        let isSelected = key == selected
        let isFuture = key > today
        let day = DayKey.parts(key).day
        return Button { onPick(key) } label: {
            VStack(spacing: 2) {
                Text("\(day)")
                    .font(.numeric(15, .semibold))
                Circle()
                    .fill(logged ? (isSelected ? Color.white : Theme.accent) : .clear)
                    .frame(width: 5, height: 5)
            }
            .foregroundStyle(isSelected ? Color.white : isFuture ? Theme.futureDay : Theme.ink)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(isSelected ? Theme.accent : .clear, in: Capsule())
            .overlay {
                if key == today && !isSelected { Capsule().strokeBorder(Theme.accent, lineWidth: 1.5) }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(CalendarDayStyle())
        .disabled(isFuture)
        .accessibilityLabel(
            "\(DayKey.weekdayLong[DayKey.weekday(key)]), \(DayKey.monthLong[month.month - 1]) \(day)"
                + (key == today ? ", today" : "") + (logged ? ", has a workout" : "")
        )
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("cal-\(key)")
    }

    private func monthButton(_ symbol: String, label: String, id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(symbol)
                .font(.numeric(18, .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 40, height: 40)
                .background(Theme.surface, in: Circle())
                .overlay(Circle().strokeBorder(Theme.border))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityIdentifier(id)
    }
}

/// A calendar day tints while pressed.
private struct CalendarDayStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? Theme.accentSoft : .clear, in: Capsule())
    }
}

/// "Title ........ Cancel"
private struct SheetHeader: View {
    let title: String
    let cancel: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.sans(18, .bold))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button("Cancel", action: cancel)
                .font(.sans(15, .semibold))
                .foregroundStyle(Theme.accent)
                .accessibilityIdentifier("sheet-cancel")
        }
    }
}
