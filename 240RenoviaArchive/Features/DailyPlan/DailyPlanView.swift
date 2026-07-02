import SwiftUI
import UniformTypeIdentifiers

struct DailyPlanView: View {
    @EnvironmentObject private var storage: AppStorage
    @StateObject private var viewModel = DailyPlanViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 20) {
                        todaySummary
                        InsightBanner(
                            icon: EnergyContext.suggested().systemImage,
                            message: viewModel.suggestionMessage
                        )

                        if !viewModel.unassignedTasks.isEmpty {
                            unassignedSection
                        }

                        SectionTitle(title: "Time Blocks", subtitle: "Drag tasks into blocks, then start focus")

                        ForEach(viewModel.blocks) { block in
                            TimeBlockCell(
                                block: block,
                                tasks: viewModel.tasks(in: block),
                                onStart: { viewModel.startBlockWithTopTask(block) },
                                taskFocus: { storage.startFocus(on: $0) },
                                taskProvider: { NSItemProvider(object: $0.id as NSString) }
                            )
                            .onDrop(of: [.text], delegate: TaskDropDelegate(blockId: block.id) { taskId in
                                viewModel.moveTask(taskId, to: block.id)
                            })
                        }

                        PrimaryButton(
                            title: viewModel.isDayClosed ? "Day Closed" : "Close Day Plan",
                            icon: viewModel.isDayClosed ? "checkmark.seal.fill" : "moon.stars.fill",
                            disabled: viewModel.isDayClosed
                        ) {
                            viewModel.closeDay()
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 100)
                }
                .clearScrollBackground()
            }
            .navigationTitle("Daily Plan")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button { viewModel.showAllTasks = true } label: {
                            Label("All Tasks", systemImage: "checklist")
                        }
                        Button { viewModel.exportDailyPlan() } label: {
                            Label("Export Plan", systemImage: "square.and.arrow.up")
                        }
                        Button { viewModel.showAddTask = true } label: {
                            Label("Add Task", systemImage: "plus")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle.fill")
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(Color("AppAccent"))
                    }
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .background(Color.clear)
        .onAppear { viewModel.bind(storage: storage) }
        .onReceive(NotificationCenter.default.publisher(for: .blockWrapUpRequested)) { notification in
            if let blockId = notification.object as? String {
                viewModel.prepareWrapUp(for: blockId)
            }
        }
        .sheet(isPresented: $viewModel.showAddTask) {
            TaskFormSheet(mode: .add) { title, category, priority, energy in
                let task = TaskItem(title: title, category: category, priority: priority, energyContext: energy)
                storage.addTask(task)
                FeedbackService.success()
                return true
            }
        }
        .sheet(isPresented: $viewModel.showWrapUp) {
            if let block = viewModel.wrapUpBlock {
                BlockWrapUpView(block: block)
            }
        }
        .sheet(isPresented: $viewModel.showExport) {
            ShareSheet(items: viewModel.exportItems)
        }
        .fullScreenCover(isPresented: $viewModel.showAllTasks) {
            NavigationStack {
                TaskPlannerView()
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Close") {
                                FeedbackService.lightTap()
                                viewModel.showAllTasks = false
                            }
                        }
                    }
            }
            .environmentObject(storage)
        }
    }

    private var todaySummary: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(storage.tasksCompletedToday)", label: "Done Today", icon: "checkmark.circle.fill")
            StatTile(value: "\(storage.focusMinutesToday)", label: "Focus Min", icon: "timer")
            StatTile(value: "\(viewModel.unassignedTasks.count)", label: "Unassigned", icon: "tray")
        }
    }

    private var unassignedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Unassigned", subtitle: "Drag into a block below")
            AppCard(accent: Color("AppAccent")) {
                VStack(spacing: 8) {
                    ForEach(viewModel.unassignedTasks) { task in
                        TaskDragCell(task: task) { storage.startFocus(on: task) }
                            .onDrag { NSItemProvider(object: task.id as NSString) }
                    }
                }
            }
        }
        .onDrop(of: [.text], delegate: TaskDropDelegate(blockId: nil) { taskId in
            viewModel.moveTask(taskId, to: nil)
        })
    }
}
