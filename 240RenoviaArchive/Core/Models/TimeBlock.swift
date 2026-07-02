import Foundation

struct TimeBlock: Identifiable, Codable, Equatable, Hashable {
    var id: String
    var label: String
    var startHour: Int
    var startMinute: Int
    var endHour: Int
    var endMinute: Int
    var energyContext: EnergyContext
    var taskIds: [String]
    var dateKey: String
    var isCompleted: Bool

    init(
        id: String = UUID().uuidString,
        label: String,
        startHour: Int,
        startMinute: Int = 0,
        endHour: Int,
        endMinute: Int = 0,
        energyContext: EnergyContext,
        taskIds: [String] = [],
        dateKey: String,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.label = label
        self.startHour = startHour
        self.startMinute = startMinute
        self.endHour = endHour
        self.endMinute = endMinute
        self.energyContext = energyContext
        self.taskIds = taskIds
        self.dateKey = dateKey
        self.isCompleted = isCompleted
    }

    var durationMinutes: Int {
        let start = startHour * 60 + startMinute
        let end = endHour * 60 + endMinute
        return max(end - start, 15)
    }

    var timeRangeLabel: String {
        String(format: "%02d:%02d – %02d:%02d", startHour, startMinute, endHour, endMinute)
    }

    static func defaultBlocks(for dateKey: String) -> [TimeBlock] {
        [
            TimeBlock(label: "Morning Focus", startHour: 9, endHour: 11, energyContext: .deepWork, dateKey: dateKey),
            TimeBlock(label: "Midday", startHour: 11, endHour: 13, energyContext: .calls, dateKey: dateKey),
            TimeBlock(label: "Afternoon", startHour: 13, endHour: 15, energyContext: .admin, dateKey: dateKey),
            TimeBlock(label: "Late Afternoon", startHour: 15, endHour: 17, energyContext: .deepWork, dateKey: dateKey),
            TimeBlock(label: "Evening Wrap-up", startHour: 17, endHour: 19, energyContext: .lowEnergy, dateKey: dateKey)
        ]
    }
}
