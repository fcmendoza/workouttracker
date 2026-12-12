import SwiftUI

/// One exercise on one day: the last session for reference, the sets logged so
/// far as cards (tap one to change it), and the composer pinned at the bottom
/// for logging the next set.
struct ExerciseView: View {
    @Environment(WorkoutStore.self) private var store
    let date: String
    let entryID: String

    /// nil until the reps or weight are changed, so the composer follows the
    /// last set (as the prototype's `draft` does).
    @State private var draft: SetDraft?
    @State private var editingSet: SetTarget?
    @FocusState private var focus: DraftField?
    @AppStorage(SettingsKey.weightStep) private var weightStep = WeightStep.standard

    var body: some View {
        if let entry = store.entry(entryID, on: date) {
            content(entry)
        } else {
            // The entry was removed (from another tab's copy of this day).
            Text("This exercise is no longer in the workout.")
                .font(.sans(14))
                .foregroundStyle(Theme.muted)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Theme.screen)
                .hiddenNavigationTitle("")
        }
    }

    private func content(_ entry: Entry) -> some View {
        let exercise = entry.exercise
        let last = store.lastSession(of: exercise, before: date)
        let current = draft ?? SetDraft.start(for: entry, lastSession: last?.entry)
        return VStack(spacing: 0) {
            header(entry)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 12) {
                        if let last { lastSessionBanner(last) }
                        sets(entry)
                        notes
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
                .scrollDismissesKeyboard(.interactively)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    // Out of the way while the notes are typed, or the keyboard
                    // and composer together would leave no room to see them.
                    if focus != .note {
                        composer(entry, current) { id in
                            // After the new card is laid out.
                            DispatchQueue.main.async {
                                withAnimation(.snappy) { proxy.scrollTo(id, anchor: .bottom) }
                            }
                        }
                    }
                }
                .onChange(of: focus) { _, field in
                    guard field == .note else { return }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        withAnimation(.snappy) { proxy.scrollTo(NotesAnchor.id, anchor: .bottom) }
                    }
                }
            }
        }
        .background(Theme.screen)
        .hiddenNavigationTitle(exercise.name)
        .keyboardDoneButton { focus = nil }
        .sheet(item: $editingSet) { target in
            SetSheet(
                number: target.number,
                exercise: exercise,
                set: target.set,
                onSave: { saved in
                    store.updateSet(saved.id, in: entryID, on: date) { $0 = saved }
                    editingSet = nil
                },
                onDelete: {
                    withAnimation(.snappy) { store.deleteSet(target.set.id, in: entryID, on: date) }
                    editingSet = nil
                }
            )
        }
    }

    private func header(_ entry: Entry) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(entry.exercise.name)
                .font(.sans(26, .bold))
                .tracking(-0.3)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 8) {
                TagPill(text: entry.exercise.tag, vertical: 3, horizontal: 9)
                Text(entry.sets.isEmpty ? "No sets yet" : Summary.counts(sets: entry.sets.count, reps: entry.totalReps))
                    .font(.sans(13))
                    .foregroundStyle(Theme.muted)
                    .accessibilityIdentifier("exercise-totals")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }

    private func lastSessionBanner(_ last: (date: String, entry: Entry)) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            lastSessionSummary(last)
            if !last.entry.note.isEmpty {
                Text("Last note: \u{201C}\(last.entry.note)\u{201D}")
                    .font(.sans(12, .italic))
                    .lineSpacing(2)
                    .foregroundStyle(Theme.muted)
                    .padding(.horizontal, 14)
                    .accessibilityIdentifier("last-note")
            }
        }
    }

    private func lastSessionSummary(_ last: (date: String, entry: Entry)) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("Last · \(DayKey.short(last.date))")
                .font(.sans(12, .semibold))
                .fixedSize()
            Spacer(minLength: 0)
            Text(Summary.entry(last.entry))
                .font(.numeric(14, .medium))
                .multilineTextAlignment(.trailing)
        }
        .foregroundStyle(Theme.navy)
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("last-session")
    }

    // MARK: Sets

    @ViewBuilder
    private func sets(_ entry: Entry) -> some View {
        if entry.sets.isEmpty {
            Text("No sets yet. Log your first one below.")
                .font(.sans(14))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
        } else {
            VStack(spacing: 8) {
                ForEach(Array(entry.sets.enumerated()), id: \.element.id) { index, set in
                    setCard(number: index + 1, set: set, exercise: entry.exercise)
                        .id(set.id)
                }
            }
        }
    }

    private func setCard(number: Int, set: WorkoutSet, exercise: Exercise) -> some View {
        let reps = set.reps.isEmpty ? "0" : set.reps
        let repsWord = Num.parse(set.reps) == 1 ? "rep" : "reps"
        return Button {
            focus = nil
            editingSet = SetTarget(number: number, set: set)
        } label: {
            HStack(spacing: 14) {
                Text("\(number)")
                    .font(.numeric(13, .semibold))
                    .foregroundStyle(Theme.navy)
                    .frame(width: 28, height: 28)
                    .background(Theme.setBadge, in: Circle())
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(reps)
                            .font(.numeric(20, .semibold))
                            .foregroundStyle(Theme.ink)
                        Text(repsWord)
                            .font(.sans(13))
                            .foregroundStyle(Theme.muted)
                        Text(Summary.weight(set, of: exercise))
                            .font(.numeric(14, .medium))
                            .foregroundStyle(Theme.muted)
                            .padding(.leading, 6)
                    }
                    if !set.note.isEmpty {
                        Text(set.note)
                            .font(.sans(12, .italic))
                            .foregroundStyle(Theme.muted)
                            .multilineTextAlignment(.leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Chevron()
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
        }
        .buttonStyle(CardButtonStyle(shadow: false))
        .accessibilityLabel(
            "Set \(number): \(reps) \(repsWord), \(Summary.spokenWeight(set, of: exercise))"
                + (set.note.isEmpty ? "" : ". \(set.note)")
        )
        .accessibilityHint("Change it, add a note or delete it")
        .accessibilityIdentifier("set-\(number)")
    }

    // MARK: Notes

    private var notes: some View {
        VStack(alignment: .leading, spacing: 6) {
            FieldLabel(text: "Exercise notes").padding(.leading, 4)
            TextField(
                "Form cues, machine settings, how it felt",
                text: Binding(
                    get: { store.entry(entryID, on: date)?.note ?? "" },
                    set: { store.setNote($0, forEntry: entryID, on: date) }
                ),
                axis: .vertical
            )
            .lineLimit(3...)
            .font(.sans(14))
            .lineSpacing(2)
            .foregroundStyle(Theme.ink)
            .focused($focus, equals: .note)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(focus == .note ? Theme.accent : Theme.border))
            .background(
                RoundedRectangle(cornerRadius: 15).fill(Theme.focusRing).padding(-3).opacity(focus == .note ? 1 : 0)
            )
            .accessibilityLabel("Exercise notes")
            .accessibilityIdentifier("exercise-note")
        }
        .padding(.top, 4)
        .id(NotesAnchor.id)
    }

    // MARK: Composer

    private func composer(_ entry: Entry, _ current: SetDraft, logged: @escaping (UUID) -> Void) -> some View {
        let exercise = entry.exercise
        return VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                StepperField(
                    label: "Reps", spokenName: "reps", placeholder: "0",
                    text: draftBinding(current, \.reps), field: .reps, focus: $focus
                ) { direction in
                    var next = draft ?? current
                    next.stepReps(direction)
                    draft = next
                }
                StepperField(
                    label: exercise.weightHeader,
                    spokenName: exercise.isBodyweight ? "added pounds" : "pounds",
                    placeholder: exercise.weightPlaceholder,
                    text: draftBinding(current, \.lb), field: .lb, focus: $focus
                ) { direction in
                    var next = draft ?? current
                    next.stepWeight(direction, by: WeightStep.clamped(weightStep), bodyweight: exercise.isBodyweight)
                    draft = next
                }
            }
            Button("Log set \(entry.sets.count + 1)") {
                focus = nil
                let set = draft ?? current
                let id = withAnimation(.snappy) {
                    store.addSet(reps: set.reps, lb: set.lb, to: entryID, on: date)
                }
                logged(id)
            }
            .buttonStyle(PrimaryButtonStyle(height: 50, fontSize: 16))
            .disabled(!current.canLog)
            .accessibilityIdentifier("log-set")
        }
        .padding(.top, 14)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .background(Theme.surface.shadow(color: Theme.cardShadow, radius: 8, y: -4))
        .overlay(alignment: .top) { Theme.border.frame(height: 1) }
    }

    private func draftBinding(_ current: SetDraft, _ key: WritableKeyPath<SetDraft, String>) -> Binding<String> {
        Binding {
            (draft ?? current)[keyPath: key]
        } set: { value in
            var next = draft ?? current
            next[keyPath: key] = value
            draft = next
        }
    }
}

private enum DraftField: Hashable {
    case reps
    case lb
    case note
}

private enum NotesAnchor {
    static let id = "exercise-notes"
}

private struct SetTarget: Identifiable {
    let number: Int
    let set: WorkoutSet
    var id: UUID { self.set.id }
}

/// A label over a capsule with − and + either side of a number you can also
/// type. Holding − or + repeats.
private struct StepperField: View {
    let label: String
    let spokenName: String
    let placeholder: String
    @Binding var text: String
    let field: DraftField
    let focus: FocusState<DraftField?>.Binding
    let step: (Double) -> Void

    private var id: String { field == .reps ? "draft-reps" : "draft-lb" }
    private var isFocused: Bool { focus.wrappedValue == field }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            FieldLabel(text: label)
            HStack(spacing: 0) {
                stepButton("\u{2212}", "Decrease \(spokenName)", "\(id)-minus") { step(-1) }
                TextField(placeholder, text: $text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.center)
                    .font(.numeric(20, .bold))
                    .foregroundStyle(Theme.ink)
                    .focused(focus, equals: field)
                    .frame(maxHeight: .infinity)
                    .accessibilityLabel(spokenName.prefix(1).uppercased() + spokenName.dropFirst())
                    .accessibilityIdentifier(id)
                stepButton("+", "Increase \(spokenName)", "\(id)-plus") { step(1) }
            }
            .frame(height: 48)
            .background(Theme.surface)
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(isFocused ? Theme.accent : Theme.border))
            .animation(.easeOut(duration: 0.12), value: isFocused)
        }
        .frame(maxWidth: .infinity)
    }

    private func stepButton(_ symbol: String, _ label: String, _ id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(symbol)
        }
        .buttonStyle(StepButtonStyle())
        .buttonRepeatBehavior(.enabled)
        .accessibilityLabel(label)
        .accessibilityIdentifier(id)
    }
}

/// The 44 pt grey ends of a stepper capsule.
private struct StepButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.numeric(22, .semibold))
            .foregroundStyle(Theme.accent)
            .frame(width: 44)
            .frame(maxHeight: .infinity)
            .background(configuration.isPressed ? Theme.accentSoft : Theme.background)
            .contentShape(Rectangle())
    }
}
