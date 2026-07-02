import Foundation

enum TaskPriority: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
}

enum TaskCategory: String, Codable, CaseIterable, Identifiable {
    case work
    case personal
    case health
    case learning
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .work: return "Work"
        case .personal: return "Personal"
        case .health: return "Health"
        case .learning: return "Learning"
        case .other: return "Other"
        }
    }
}

struct TaskItem: Identifiable, Codable, Equatable, Hashable {
    var id: String
    var title: String
    var category: TaskCategory
    var priority: TaskPriority
    var energyContext: EnergyContext
    var completed: Bool
    var createdAt: Date
    var scheduledDateKey: String
    var blockId: String?
    var snoozedUntilDateKey: String?

    init(
        id: String = UUID().uuidString,
        title: String,
        category: TaskCategory = .work,
        priority: TaskPriority = .medium,
        energyContext: EnergyContext = .deepWork,
        completed: Bool = false,
        createdAt: Date = Date(),
        scheduledDateKey: String? = nil,
        blockId: String? = nil,
        snoozedUntilDateKey: String? = nil
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.priority = priority
        self.energyContext = energyContext
        self.completed = completed
        self.createdAt = createdAt
        self.scheduledDateKey = scheduledDateKey ?? HabitItem.dateKey(for: createdAt)
        self.blockId = blockId
        self.snoozedUntilDateKey = snoozedUntilDateKey
    }

    enum CodingKeys: String, CodingKey {
        case id, title, category, priority, energyContext, completed, createdAt
        case scheduledDateKey, blockId, snoozedUntilDateKey
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        category = try container.decode(TaskCategory.self, forKey: .category)
        priority = try container.decode(TaskPriority.self, forKey: .priority)
        energyContext = try container.decodeIfPresent(EnergyContext.self, forKey: .energyContext) ?? .deepWork
        completed = try container.decode(Bool.self, forKey: .completed)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        scheduledDateKey = try container.decodeIfPresent(String.self, forKey: .scheduledDateKey)
            ?? HabitItem.dateKey(for: createdAt)
        blockId = try container.decodeIfPresent(String.self, forKey: .blockId)
        snoozedUntilDateKey = try container.decodeIfPresent(String.self, forKey: .snoozedUntilDateKey)
    }
}
