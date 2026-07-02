import Combine
import Foundation

@MainActor
final class DailyPlanViewModel: ObservableObject {
    @Published var showAddTask = false
    @Published var showAllTasks = false
    @Published var showWrapUp = false
    @Published var wrapUpBlock: TimeBlock?
    @Published var showExport = false
    @Published var exportItems: [Any] = []

    private var storage: AppStorage?

    func bind(storage: AppStorage) {
        self.storage = storage
        storage.ensureBlocksForToday()
    }

    var suggestionMessage: String {
        EnergyContext.suggestionMessage()
    }

    var blocks: [TimeBlock] {
        storage?.timeBlocks ?? []
    }

    var unassignedTasks: [TaskItem] {
        storage?.unassignedTasksForToday() ?? []
    }

    func tasks(in block: TimeBlock) -> [TaskItem] {
        storage?.tasks(in: block) ?? []
    }

    func moveTask(_ taskId: String, to blockId: String?) {
        FeedbackService.mediumTap()
        storage?.moveTask(taskId, toBlockId: blockId)
    }

    func startBlock(_ block: TimeBlock) {
        FeedbackService.mediumTap()
        storage?.startBlock(block)
    }

    func startBlockWithTopTask(_ block: TimeBlock) {
        let topTask = tasks(in: block).first(where: { !$0.completed })
        FeedbackService.mediumTap()
        storage?.startBlock(block, taskId: topTask?.id)
    }

    func closeDay() {
        FeedbackService.mediumTap()
        storage?.closeDayPlan()
        FeedbackService.success()
    }

    func prepareWrapUp(for blockId: String) {
        guard let block = storage?.timeBlocks.first(where: { $0.id == blockId }) else { return }
        wrapUpBlock = block
        showWrapUp = true
    }

    func exportDailyPlan() {
        guard let storage else { return }
        let text = ExportService.dailyPlanText(storage: storage)
        if let pdf = ExportService.pdfData(from: text, title: "Daily Plan") {
            exportItems = [pdf]
        } else {
            exportItems = [text]
        }
        showExport = true
        FeedbackService.lightTap()
    }

    var isDayClosed: Bool {
        storage?.isDayPlanClosedToday ?? false
    }
}
