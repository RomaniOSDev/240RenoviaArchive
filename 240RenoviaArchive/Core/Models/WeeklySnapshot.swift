import Foundation

struct WeeklySnapshot: Identifiable, Codable, Equatable {
    var id: String
    var weekKey: String
    var weekLabel: String
    var tasksCompleted: Int
    var focusMinutes: Int
    var habitsKept: Int
    var whatWorked: String
    var whatBlocked: String
    var topPriority: String
    var createdAt: Date

    init(
        id: String = UUID().uuidString,
        weekKey: String,
        weekLabel: String,
        tasksCompleted: Int,
        focusMinutes: Int,
        habitsKept: Int,
        whatWorked: String,
        whatBlocked: String,
        topPriority: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.weekKey = weekKey
        self.weekLabel = weekLabel
        self.tasksCompleted = tasksCompleted
        self.focusMinutes = focusMinutes
        self.habitsKept = habitsKept
        self.whatWorked = whatWorked
        self.whatBlocked = whatBlocked
        self.topPriority = topPriority
        self.createdAt = createdAt
    }
}
