import Combine
import Foundation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var showDailyPlan = false
    @Published var showAddTask = false

    private var storage: AppStorage?

    func bind(storage: AppStorage) {
        self.storage = storage
        storage.ensureBlocksForToday()
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Good night"
        }
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d"
        return formatter.string(from: Date())
    }

    var tasksDoneToday: Int { storage?.tasksCompletedToday ?? 0 }
    var focusMinutesToday: Int { storage?.focusMinutesToday ?? 0 }
    var streakDays: Int { storage?.streakDays ?? 0 }
    var openTasksCount: Int { storage?.unassignedTasksForToday().count ?? 0 }

    var nextBlock: TimeBlock? {
        storage?.timeBlocks.first(where: { !$0.isCompleted })
    }

    var nextBlockTasks: [TaskItem] {
        guard let block = nextBlock else { return [] }
        return storage?.tasks(in: block).filter { !$0.completed } ?? []
    }

    var todayHabits: [HabitItem] {
        Array((storage?.habits ?? []).prefix(5))
    }

    var habitsCompletedToday: Int {
        todayHabits.filter { $0.isCompleted(on: Date()) }.count
    }

    var previewTasks: [TaskItem] {
        let unassigned = storage?.unassignedTasksForToday() ?? []
        if !unassigned.isEmpty {
            return Array(unassigned.prefix(3))
        }
        return Array((storage?.tasks.filter { !$0.completed } ?? []).prefix(3))
    }

    var unlockedAchievements: Int {
        AchievementDefinition.all.filter { storage?.isAchievementUnlocked($0.id) == true }.count
    }

    var totalAchievements: Int { AchievementDefinition.all.count }

    var insightMessage: String {
        EnergyContext.suggestionMessage()
    }

    var suggestedContext: EnergyContext {
        EnergyContext.suggested()
    }

    func openTab(_ route: AppTabRoute) {
        storage?.requestedTab = route
    }

    func startNextBlock() {
        guard let block = nextBlock else {
            openTab(.plan)
            return
        }
        storage?.startBlock(block, taskId: nextBlockTasks.first?.id)
    }

    func startQuickFocus() {
        if let task = previewTasks.first {
            storage?.startFocus(on: task)
        } else {
            storage?.focusLaunchRequest = FocusLaunchRequest(durationMinutes: storage?.sessionDurationMin ?? 25)
            storage?.requestedTab = .focusHabits
            NotificationCenter.default.post(name: .focusLaunchRequested, object: nil)
        }
    }

    func addQuickTask(title: String, category: TaskCategory, priority: TaskPriority, energy: EnergyContext) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        storage?.addTask(TaskItem(title: trimmed, category: category, priority: priority, energyContext: energy))
        FeedbackService.mediumTap()
        FeedbackService.success()
        return true
    }
}
