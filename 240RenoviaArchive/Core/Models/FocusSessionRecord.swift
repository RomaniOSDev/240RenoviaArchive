import Foundation

struct FocusSessionRecord: Identifiable, Codable, Equatable {
    var id: String
    var date: Date
    var durationMinutes: Int
    var completed: Bool
    var taskId: String?
    var taskTitle: String?
    var categoryRaw: String?
    var energyContextRaw: String?
    var blockId: String?

    init(
        id: String = UUID().uuidString,
        date: Date = Date(),
        durationMinutes: Int,
        completed: Bool = true,
        taskId: String? = nil,
        taskTitle: String? = nil,
        categoryRaw: String? = nil,
        energyContextRaw: String? = nil,
        blockId: String? = nil
    ) {
        self.id = id
        self.date = date
        self.durationMinutes = durationMinutes
        self.completed = completed
        self.taskId = taskId
        self.taskTitle = taskTitle
        self.categoryRaw = categoryRaw
        self.energyContextRaw = energyContextRaw
        self.blockId = blockId
    }

    var displayLabel: String {
        if let taskTitle, !taskTitle.isEmpty {
            return "\(durationMinutes) min on: \(taskTitle)"
        }
        return "\(durationMinutes) min focus session"
    }
}
