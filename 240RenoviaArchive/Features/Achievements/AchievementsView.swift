import SwiftUI

struct AchievementsView: View {
    @EnvironmentObject private var storage: AppStorage

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 20) {
                        summaryCard

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(AchievementDefinition.all) { achievement in
                                AchievementBadgeCard(
                                    achievement: achievement,
                                    isUnlocked: storage.isAchievementUnlocked(achievement.id)
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 100)
                }
                .clearScrollBackground()
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .background(Color.clear)
    }

    private var summaryCard: some View {
        SurfaceCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Summary")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))

                HStack {
                    metricItem(value: "\(storage.tasksCompleted)", label: "Tasks Done")
                    Spacer()
                    metricItem(value: "\(storage.focusSessionsCompleted)", label: "Focus Sessions")
                }

                HStack {
                    metricItem(value: "\(storage.habitCheckIns)", label: "Habit Check-Ins")
                    Spacer()
                    metricItem(value: "\(storage.longestStreak)", label: "Best Streak")
                }

                HStack {
                    metricItem(value: "\(storage.totalFocusMinutes)", label: "Focus Minutes")
                    Spacer()
                    metricItem(
                        value: "\(unlockedCount)/\(AchievementDefinition.all.count)",
                        label: "Badges"
                    )
                }
            }
        }
    }

    private var unlockedCount: Int {
        AchievementDefinition.all.filter { storage.isAchievementUnlocked($0.id) }.count
    }

    private func metricItem(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(Color("AppAccent"))
            Text(label)
                .font(.caption)
                .foregroundStyle(Color("AppTextSecondary"))
        }
    }
}

private struct AchievementBadgeCard: View {
    let achievement: AchievementDefinition
    let isUnlocked: Bool

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: achievement.systemImage)
                .font(.title)
                .foregroundStyle(isUnlocked ? Color("AppAccent") : Color("AppTextSecondary").opacity(0.5))

            Text(achievement.title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)

            Text(achievement.description)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 140)
        .depthSurface(cornerRadius: 16, elevation: isUnlocked ? .card : .low)
        .opacity(isUnlocked ? 1 : 0.55)
        .overlay {
            if isUnlocked {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color("AppAccent").opacity(0.5), lineWidth: 1)
            }
        }
    }
}
