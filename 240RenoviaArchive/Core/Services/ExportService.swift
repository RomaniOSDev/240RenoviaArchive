import Foundation
import UIKit

enum ExportService {
    static func dailyPlanText(storage: AppStorage) -> String {
        let todayKey = storage.todayDateKey
        var lines: [String] = ["DAILY PLAN — \(todayKey)", ""]

        lines.append(EnergyContext.suggestionMessage())
        lines.append("")

        let unassigned = storage.unassignedTasksForToday()
        if !unassigned.isEmpty {
            lines.append("UNASSIGNED")
            for task in unassigned {
                lines.append("• \(task.title) [\(task.energyContext.displayName)]")
            }
            lines.append("")
        }

        for block in storage.timeBlocks {
            lines.append("\(block.timeRangeLabel) — \(block.label) (\(block.energyContext.displayName))")
            let tasks = storage.tasks(in: block)
            if tasks.isEmpty {
                lines.append("  (no tasks)")
            } else {
                for task in tasks {
                    let mark = task.completed ? "✓" : "○"
                    lines.append("  \(mark) \(task.title)")
                }
            }
            lines.append("")
        }

        lines.append("Tasks completed today: \(storage.tasksCompletedToday)")
        lines.append("Focus minutes today: \(storage.focusMinutesToday)")
        return lines.joined(separator: "\n")
    }

    static func weeklySnapshotText(_ snapshot: WeeklySnapshot) -> String {
        """
        WEEKLY REVIEW — \(snapshot.weekLabel)

        Tasks completed: \(snapshot.tasksCompleted)
        Focus minutes: \(snapshot.focusMinutes)
        Habits kept: \(snapshot.habitsKept)

        What worked?
        \(snapshot.whatWorked)

        What blocked you?
        \(snapshot.whatBlocked)

        Top priority next week:
        \(snapshot.topPriority)
        """
    }

    static func pdfData(from text: String, title: String) -> Data? {
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        return renderer.pdfData { context in
            context.beginPage()
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor.white
            ]
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 18),
                .foregroundColor: UIColor.white
            ]
            title.draw(at: CGPoint(x: 40, y: 40), withAttributes: titleAttributes)
            text.draw(
                in: CGRect(x: 40, y: 80, width: pageRect.width - 80, height: pageRect.height - 120),
                withAttributes: attributes
            )
        }
    }
}
