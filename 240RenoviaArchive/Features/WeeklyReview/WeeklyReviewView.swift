import SwiftUI

struct WeeklyReviewView: View {
    @EnvironmentObject private var storage: AppStorage
    @StateObject private var viewModel = WeeklyReviewViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 20) {
                        statsCard
                        formSection

                        if !viewModel.snapshots.isEmpty {
                            snapshotsSection
                        }

                        achievementsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 100)
                }
                .clearScrollBackground()
            }
            .navigationTitle("Weekly Review")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .background(Color.clear)
        .onAppear { viewModel.bind(storage: storage) }
        .sheet(isPresented: $viewModel.showExport) {
            ShareSheet(items: viewModel.exportItems)
        }
    }

    private var statsCard: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 14) {
                Text(viewModel.weekLabel)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                HStack(spacing: 10) {
                    StatTile(value: "\(viewModel.weekStats.tasks)", label: "Tasks Done", icon: "checkmark.circle")
                    StatTile(value: "\(viewModel.weekStats.focusMinutes)", label: "Focus Min", icon: "timer")
                    StatTile(value: "\(viewModel.weekStats.habits)", label: "Habits", icon: "flame")
                }
            }
        }
    }

    private var formSection: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(alignment: .leading, spacing: 16) {
                SectionTitle(title: "Reflection", subtitle: "Capture what you learned this week")

                questionField("What worked?", text: $viewModel.whatWorked)
                questionField("What blocked you?", text: $viewModel.whatBlocked)
                questionField("Top priority next week?", text: $viewModel.topPriority)

                if let error = viewModel.errorMessage {
                    Text(error).font(.caption).foregroundStyle(.red)
                }

                PrimaryButton(title: "Save Weekly Snapshot", icon: "square.and.arrow.down") {
                    if viewModel.save() {
                        FeedbackService.mediumTap()
                    }
                }
            }
        }
    }

    private var snapshotsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Past Snapshots")
            ForEach(viewModel.snapshots) { snapshot in
                SnapshotCell(snapshot: snapshot) {
                    viewModel.exportSnapshot(snapshot)
                }
            }
        }
    }

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Achievements")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(AchievementDefinition.all) { achievement in
                    AchievementCell(
                        achievement: achievement,
                        unlocked: storage.isAchievementUnlocked(achievement.id)
                    )
                }
            }
        }
    }

    private func questionField(_ title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))
            TextField(title, text: text, axis: .vertical)
                .lineLimit(2...4)
                .foregroundStyle(Color("AppTextPrimary"))
                .padding(14)
                .depthInset(cornerRadius: 12)
                .modifier(ShakeEffect(shakes: viewModel.shakeField ? 1 : 0))
        }
    }
}
