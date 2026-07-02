import Combine
import Foundation
import SwiftUI

@MainActor
final class TaskPlannerViewModel: ObservableObject {
    @Published var showAddSheet = false
    @Published var showDetail = false
    @Published var selectedTask: TaskItem?
    @Published var showSuccessCheckmark = false
    @Published var pulsingTaskId: String?

    private var storage: AppStorage?

    func bind(storage: AppStorage) {
        self.storage = storage
    }

    var filteredActiveTasks: [TaskItem] {
        let active = storage?.tasks.filter { !$0.completed } ?? []
        guard let filter = storage?.taskContextFilter else { return active }
        return active.filter { $0.energyContext == filter }
    }

    var activeTasks: [TaskItem] {
        filteredActiveTasks
    }

    var completedTasks: [TaskItem] {
        storage?.tasks.filter { $0.completed } ?? []
    }

    func selectTask(_ task: TaskItem) {
        FeedbackService.lightTap()
        selectedTask = task
        showDetail = true
        storage?.currentTaskId = task.id
    }

    func completeTask(_ task: TaskItem) {
        storage?.completeTask(task.id)
        FeedbackService.taskComplete()
        pulsingTaskId = task.id
        showSuccessCheckmark = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            self.pulsingTaskId = nil
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(.easeOut(duration: 0.3)) {
                self.showSuccessCheckmark = false
            }
        }
        FeedbackService.success()
    }

    func deleteTask(_ task: TaskItem) {
        FeedbackService.lightTap()
        storage?.deleteTask(task.id)
    }

    func saveTask(title: String, category: TaskCategory, priority: TaskPriority, energy: EnergyContext) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        let task = TaskItem(title: trimmed, category: category, priority: priority, energyContext: energy)
        storage?.addTask(task)
        FeedbackService.mediumTap()
        FeedbackService.success()
        return true
    }

    func updateTask(_ task: TaskItem, title: String, category: TaskCategory, priority: TaskPriority, energy: EnergyContext) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let storage else { return false }
        guard let index = storage.tasks.firstIndex(where: { $0.id == task.id }) else { return false }

        storage.tasks[index].title = trimmed
        storage.tasks[index].category = category
        storage.tasks[index].priority = priority
        storage.tasks[index].energyContext = energy
        FeedbackService.mediumTap()
        FeedbackService.success()
        return true
    }

    func focusOnTask(_ task: TaskItem) {
        storage?.startFocus(on: task)
    }
}
