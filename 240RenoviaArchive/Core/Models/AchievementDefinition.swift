import Foundation

struct AchievementDefinition: Identifiable {
    let id: String
    let title: String
    let description: String
    let systemImage: String

    static let all: [AchievementDefinition] = [
        AchievementDefinition(
            id: "first_task",
            title: "First Task",
            description: "Completed your first task.",
            systemImage: "checkmark.circle.fill"
        ),
        AchievementDefinition(
            id: "task_novice",
            title: "Task Novice",
            description: "Completed ten tasks.",
            systemImage: "list.bullet.clipboard.fill"
        ),
        AchievementDefinition(
            id: "focus_starter",
            title: "Focus Starter",
            description: "Initiated your first focus session.",
            systemImage: "timer"
        ),
        AchievementDefinition(
            id: "habit_tracker",
            title: "Habit Tracker",
            description: "Habit Check-In reached five times.",
            systemImage: "calendar.badge.checkmark"
        ),
        AchievementDefinition(
            id: "power_user",
            title: "Power User",
            description: "Reached 50 items.",
            systemImage: "star.fill"
        ),
        AchievementDefinition(
            id: "three_day_streak",
            title: "Three-Day Streak",
            description: "Used the app 3 days in a row.",
            systemImage: "flame.fill"
        ),
        AchievementDefinition(
            id: "week_long_habit",
            title: "Week-Long Habit",
            description: "Used the app 7 days in a row.",
            systemImage: "calendar"
        ),
        AchievementDefinition(
            id: "time_invested",
            title: "Time Invested",
            description: "Spent 60 minutes total in the app.",
            systemImage: "clock.fill"
        )
    ]
}
