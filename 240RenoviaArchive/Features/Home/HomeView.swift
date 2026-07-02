import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var storage: AppStorage
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 18) {
                        HomeHeroWidget(
                            greeting: viewModel.greeting,
                            date: viewModel.formattedDate,
                            streak: viewModel.streakDays
                        )

                        HomeStatsWidget(
                            tasksDone: viewModel.tasksDoneToday,
                            focusMin: viewModel.focusMinutesToday,
                            openTasks: viewModel.openTasksCount,
                            habitsDone: viewModel.habitsCompletedToday,
                            habitsTotal: max(viewModel.todayHabits.count, 1)
                        )

                        HomeInsightWidget(
                            context: viewModel.suggestedContext,
                            message: viewModel.insightMessage
                        )

                        HomeQuickActionsWidget(
                            onPlan: { viewModel.showDailyPlan = true },
                            onFocus: { viewModel.startQuickFocus() },
                            onReview: { viewModel.openTab(.review) },
                            onAddTask: { viewModel.showAddTask = true }
                        )

                        HomeNextBlockWidget(
                            block: viewModel.nextBlock,
                            tasks: viewModel.nextBlockTasks,
                            onStart: { viewModel.startNextBlock() },
                            onOpenPlan: { viewModel.showDailyPlan = true }
                        )

                        HStack(alignment: .top, spacing: 12) {
                            HomeFocusWidget(
                                minutesToday: viewModel.focusMinutesToday,
                                sessionGoal: max(storage.sessionDurationMin * 2, 25),
                                onStart: { viewModel.startQuickFocus() }
                            )
                        }

                        HomeHabitsWidget(
                            habits: viewModel.todayHabits,
                            completedCount: viewModel.habitsCompletedToday,
                            onOpen: { viewModel.openTab(.focusHabits) }
                        )

                        HomeTasksWidget(
                            tasks: viewModel.previewTasks,
                            onOpenPlan: { viewModel.showDailyPlan = true },
                            onFocus: { storage.startFocus(on: $0) }
                        )

                        HomeAchievementsWidget(
                            unlocked: viewModel.unlockedAchievements,
                            total: viewModel.totalAchievements,
                            onOpen: { viewModel.openTab(.review) }
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 100)
                }
                .clearScrollBackground()
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .background(Color.clear)
        .onAppear { viewModel.bind(storage: storage) }
        .fullScreenCover(isPresented: $viewModel.showDailyPlan) {
            NavigationStack {
                DailyPlanView()
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Close") {
                                FeedbackService.lightTap()
                                viewModel.showDailyPlan = false
                            }
                        }
                    }
            }
            .environmentObject(storage)
        }
        .sheet(isPresented: $viewModel.showAddTask) {
            TaskFormSheet(mode: .add) { title, category, priority, energy in
                viewModel.addQuickTask(title: title, category: category, priority: priority, energy: energy)
            }
        }
    }
}
