import Foundation

struct FocusLaunchRequest: Codable, Equatable {
    var taskId: String?
    var taskTitle: String?
    var blockId: String?
    var durationMinutes: Int
    var energyContext: EnergyContext?
}
