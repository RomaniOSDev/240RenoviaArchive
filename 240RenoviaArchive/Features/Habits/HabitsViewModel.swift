import Combine
import Foundation

@MainActor
final class HabitsViewModel: ObservableObject {
    @Published var showAddSheet = false
    @Published var editingHabit: HabitItem?
    @Published var pulsingHabitId: String?

    private var storage: AppStorage?

    func bind(storage: AppStorage) {
        self.storage = storage
    }

    var habits: [HabitItem] {
        storage?.habits ?? []
    }

    var selectedView: String {
        get { storage?.habitsSelectedView ?? "Today" }
        set { storage?.habitsSelectedView = newValue }
    }

    func toggleCheckIn(_ habit: HabitItem) {
        guard let storage, !habit.isCompleted(on: Date()) else { return }
        storage.checkInHabit(habit.id)
        FeedbackService.habitComplete()
        FeedbackService.success()
        pulsingHabitId = habit.id
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            self.pulsingHabitId = nil
        }
    }

    func deleteHabit(_ habit: HabitItem) {
        FeedbackService.lightTap()
        storage?.deleteHabit(habit.id)
    }

    func saveHabit(title: String, frequency: HabitFrequency) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }

        if var editing = editingHabit, let storage,
           let index = storage.habits.firstIndex(where: { $0.id == editing.id }) {
            editing.title = trimmed
            editing.frequency = frequency
            storage.habits[index] = editing
        } else {
            let habit = HabitItem(title: trimmed, frequency: frequency)
            storage?.addHabit(habit)
        }

        FeedbackService.mediumTap()
        FeedbackService.success()
        editingHabit = nil
        return true
    }

    func startEdit(_ habit: HabitItem) {
        FeedbackService.lightTap()
        editingHabit = habit
        showAddSheet = true
    }

    func prepareAdd() {
        editingHabit = nil
        showAddSheet = true
    }
}
