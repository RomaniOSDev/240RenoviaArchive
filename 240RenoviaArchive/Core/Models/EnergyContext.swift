import Foundation

enum EnergyContext: String, Codable, CaseIterable, Identifiable, Hashable {
    case deepWork
    case admin
    case calls
    case lowEnergy

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .deepWork: return "Deep Work"
        case .admin: return "Admin"
        case .calls: return "Calls"
        case .lowEnergy: return "Low Energy"
        }
    }

    var systemImage: String {
        switch self {
        case .deepWork: return "brain.head.profile"
        case .admin: return "doc.text.fill"
        case .calls: return "phone.fill"
        case .lowEnergy: return "leaf.fill"
        }
    }

    /// Simple time-of-day rules — no GPS, no ML.
    static func suggested(for date: Date = Date(), calendar: Calendar = .current) -> EnergyContext {
        let hour = calendar.component(.hour, from: date)
        switch hour {
        case 6..<11: return .deepWork
        case 11..<14: return .calls
        case 14..<17: return .admin
        default: return .lowEnergy
        }
    }

    static func suggestionMessage(for date: Date = Date(), calendar: Calendar = .current) -> String {
        let context = suggested(for: date, calendar: calendar)
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        let time = formatter.string(from: date)
        return "It's \(time) — good time for \(context.displayName)."
    }
}
