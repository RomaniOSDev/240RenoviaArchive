import Foundation

enum HabitCycleType: String, Codable, CaseIterable, Identifiable {
    case standard
    case startOfDayReview
    case endOfDayShutdown
    case weeklyPlanning

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .standard: return "Standard"
        case .startOfDayReview: return "Start-of-Day Review"
        case .endOfDayShutdown: return "End-of-Day Shutdown"
        case .weeklyPlanning: return "Weekly Planning"
        }
    }
}

enum HabitFrequency: String, Codable, CaseIterable, Identifiable {
    case daily
    case weekdays
    case weekly

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .daily: return "Daily"
        case .weekdays: return "Weekdays"
        case .weekly: return "Weekly"
        }
    }
}

struct HabitItem: Identifiable, Codable, Equatable {
    var id: String
    var title: String
    var frequency: HabitFrequency
    var cycleType: HabitCycleType
    var streak: Int
    var completedDates: [String]
    var createdAt: Date

    init(
        id: String = UUID().uuidString,
        title: String,
        frequency: HabitFrequency = .daily,
        cycleType: HabitCycleType = .standard,
        streak: Int = 0,
        completedDates: [String] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.frequency = frequency
        self.cycleType = cycleType
        self.streak = streak
        self.completedDates = completedDates
        self.createdAt = createdAt
    }

    enum CodingKeys: String, CodingKey {
        case id, title, frequency, cycleType, streak, completedDates, createdAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        frequency = try container.decode(HabitFrequency.self, forKey: .frequency)
        cycleType = try container.decodeIfPresent(HabitCycleType.self, forKey: .cycleType) ?? .standard
        streak = try container.decode(Int.self, forKey: .streak)
        completedDates = try container.decode([String].self, forKey: .completedDates)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
    }

    func isCompleted(on date: Date, calendar: Calendar = .current) -> Bool {
        let key = Self.dateKey(for: date, calendar: calendar)
        return completedDates.contains(key)
    }

    func weekProgress(calendar: Calendar = .current) -> Double {
        let today = calendar.startOfDay(for: Date())
        var completed = 0
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            if isCompleted(on: day, calendar: calendar) {
                completed += 1
            }
        }
        return Double(completed) / 7.0
    }

    static func dateKey(for date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        let year = components.year ?? 0
        let month = components.month ?? 0
        let day = components.day ?? 0
        return String(format: "%04d-%02d-%02d", year, month, day)
    }

    static let cycleDefaults: [HabitItem] = [
        HabitItem(title: "Start-of-Day Review", frequency: .daily, cycleType: .startOfDayReview),
        HabitItem(title: "End-of-Day Shutdown", frequency: .daily, cycleType: .endOfDayShutdown),
        HabitItem(title: "Weekly Planning", frequency: .weekly, cycleType: .weeklyPlanning)
    ]
}
