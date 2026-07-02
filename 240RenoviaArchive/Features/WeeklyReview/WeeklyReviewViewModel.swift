import Combine
import Foundation

@MainActor
final class WeeklyReviewViewModel: ObservableObject {
    @Published var whatWorked = ""
    @Published var whatBlocked = ""
    @Published var topPriority = ""
    @Published var errorMessage: String?
    @Published var shakeField = false
    @Published var showExport = false
    @Published var exportItems: [Any] = []

    private var storage: AppStorage?

    func bind(storage: AppStorage) {
        self.storage = storage
        if let existing = storage.weeklySnapshots.first(where: { $0.weekKey == storage.currentWeekKey }) {
            whatWorked = existing.whatWorked
            whatBlocked = existing.whatBlocked
            topPriority = existing.topPriority
        }
    }

    var weekLabel: String {
        storage?.currentWeekLabel ?? ""
    }

    var weekStats: (tasks: Int, focusMinutes: Int, habits: Int) {
        storage?.weekStats() ?? (0, 0, 0)
    }

    var snapshots: [WeeklySnapshot] {
        storage?.weeklySnapshots ?? []
    }

    func save() -> Bool {
        let worked = whatWorked.trimmingCharacters(in: .whitespacesAndNewlines)
        let blocked = whatBlocked.trimmingCharacters(in: .whitespacesAndNewlines)
        let priority = topPriority.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !worked.isEmpty, !blocked.isEmpty, !priority.isEmpty else {
            errorMessage = "Please answer all three questions."
            FeedbackService.warning()
            shakeField = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.shakeField = false
            }
            return false
        }

        storage?.saveWeeklySnapshot(whatWorked: worked, whatBlocked: blocked, topPriority: priority)
        return true
    }

    func exportSnapshot(_ snapshot: WeeklySnapshot) {
        let text = ExportService.weeklySnapshotText(snapshot)
        if let pdf = ExportService.pdfData(from: text, title: "Weekly Review") {
            exportItems = [pdf]
        } else {
            exportItems = [text]
        }
        showExport = true
        FeedbackService.lightTap()
    }
}
