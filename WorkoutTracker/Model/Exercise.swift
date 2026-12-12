import Foundation

/// The fixed exercise catalog. `allCases` is the order the add sheet and the
/// Progress chips list them in.
enum Exercise: String, Codable, CaseIterable, Identifiable {
    case pullups, squats, dips, lateral, deltoid, triceps, shrugs, hipabd, crunch

    var id: String { rawValue }

    var name: String {
        switch self {
        case .pullups: "Pull-ups"
        case .squats: "Barbell Squats"
        case .dips: "Dips"
        case .lateral: "Lateral Dumbbell Raise"
        case .deltoid: "Deltoid Raise"
        case .triceps: "Triceps"
        case .shrugs: "Shrugs"
        case .hipabd: "Hip Abduction"
        case .crunch: "Hip Abduction Crunch"
        }
    }

    /// The label on the Progress chips.
    var shortName: String {
        switch self {
        case .pullups: "Pull-ups"
        case .squats: "Squats"
        case .dips: "Dips"
        case .lateral: "Lateral raise"
        case .deltoid: "Deltoid raise"
        case .triceps: "Triceps"
        case .shrugs: "Shrugs"
        case .hipabd: "Hip abduction"
        case .crunch: "Crunch"
        }
    }

    var tag: String {
        switch self {
        case .pullups, .dips: "Bodyweight"
        case .lateral, .triceps: "Cable machine"
        case .deltoid, .hipabd, .crunch: "Machine"
        case .shrugs: "Plates"
        case .squats: "Barbell"
        }
    }

    /// Bodyweight exercises treat the weight field as optional added lb, and
    /// have no Volume chart.
    var isBodyweight: Bool { self == .pullups || self == .dips }

    /// The reps a brand-new set starts with when there's no earlier set to copy.
    var defaultReps: String {
        switch self {
        case .pullups, .dips: "6"
        case .squats: "8"
        default: "15"
        }
    }

    /// The weight a brand-new set starts with when there's no earlier set to copy.
    var defaultWeight: String {
        switch self {
        case .pullups, .dips: ""
        case .lateral, .deltoid: "5"
        case .triceps: "10"
        case .shrugs: "35"
        case .hipabd: "100"
        case .crunch: "40"
        case .squats: "115"
        }
    }

    /// The weight column's header: "+ lb" for bodyweight, "lb" otherwise.
    var weightHeader: String { isBodyweight ? "+ lb" : "lb" }
    var weightPlaceholder: String { isBodyweight ? "BW" : "0" }
}
