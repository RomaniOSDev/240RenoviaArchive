import SwiftUI

struct TaskPlannerView: View {
    @EnvironmentObject private var storage: AppStorage
    @StateObject private var viewModel = TaskPlannerViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                Group {
                    if storage.tasks.isEmpty {
                        ScrollView {
                            VStack(spacing: 24) {
                                ChecklistIllustration()
                                    .frame(height: 160)
                                    .padding(.top, 32)
                                EmptyStateView(
                                    systemImage: "tray.full.fill",
                                    title: "No tasks yet!",
                                    message: "Get started by adding your first task! Tap '+' to add one."
                                )
                            }
                            .padding(.horizontal, 20)
                            .padding(.bottom, 100)
                        }
                        .clearScrollBackground()
                    } else {
                        ScrollView {
                            VStack(spacing: 16) {
                                FilterChipBar(selected: $storage.taskContextFilter) { filter in
                                    storage.taskContextFilter = filter
                                }

                                if !viewModel.activeTasks.isEmpty {
                                    SectionTitle(title: "Active Tasks", subtitle: "\(viewModel.activeTasks.count) open")
                                    ForEach(viewModel.activeTasks) { task in
                                        taskRow(task)
                                    }
                                }

                                if !viewModel.completedTasks.isEmpty {
                                    SectionTitle(title: "Completed", subtitle: "\(viewModel.completedTasks.count) done")
                                    ForEach(viewModel.completedTasks) { task in
                                        taskRow(task)
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 12)
                            .padding(.bottom, 100)
                        }
                        .clearScrollBackground()
                    }
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        FloatingActionButton(title: "Add Task", systemImage: "plus") {
                            viewModel.showAddSheet = true
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                }

                SuccessCheckmarkOverlay(isVisible: $viewModel.showSuccessCheckmark)
            }
            .navigationTitle("Task Planner")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .background(Color.clear)
        .onAppear { viewModel.bind(storage: storage) }
        .sheet(isPresented: $viewModel.showAddSheet) {
            TaskFormSheet(mode: .add) { title, category, priority, energy in
                viewModel.saveTask(title: title, category: category, priority: priority, energy: energy)
            }
        }
        .navigationDestination(isPresented: $viewModel.showDetail) {
            if let task = viewModel.selectedTask {
                TaskDetailView(task: task, viewModel: viewModel)
            }
        }
    }

    @ViewBuilder
    private func taskRow(_ task: TaskItem) -> some View {
        Button {
            viewModel.selectTask(task)
        } label: {
            TaskCell(
                task: task,
                isPulsing: viewModel.pulsingTaskId == task.id,
                onFocus: task.completed ? nil : { viewModel.focusOnTask(task) }
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            if !task.completed {
                Button {
                    viewModel.completeTask(task)
                } label: {
                    Label("Complete", systemImage: "checkmark")
                }
                Button {
                    viewModel.focusOnTask(task)
                } label: {
                    Label("Focus on This", systemImage: "timer")
                }
            }
            Button(role: .destructive) {
                viewModel.deleteTask(task)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

private struct ChecklistIllustration: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(DepthStyle.surfaceGradient())
                .frame(width: 180, height: 200)
                .depthBorder(cornerRadius: 24)
                .compositingGroup()
                .depthShadow(.raised)
            VStack(alignment: .leading, spacing: 16) {
                ForEach(0..<4, id: \.self) { index in
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color("AppAccent"), lineWidth: 2)
                            .frame(width: 22, height: 22)
                            .overlay {
                                if index < 2 {
                                    Image(systemName: "checkmark")
                                        .font(.caption2.bold())
                                        .foregroundStyle(Color("AppAccent"))
                                }
                            }
                        Capsule()
                            .fill(Color("AppTextSecondary").opacity(0.25))
                            .frame(width: 90, height: 8)
                    }
                }
            }
        }
    }
}

struct TaskDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var storage: AppStorage
    let task: TaskItem
    @ObservedObject var viewModel: TaskPlannerViewModel
    @State private var showEditSheet = false

    private var liveTask: TaskItem {
        storage.tasks.first(where: { $0.id == task.id }) ?? task
    }

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(spacing: 18) {
                    TaskCell(task: liveTask, showChevron: false)

                    AppCard(accent: Color("AppPrimary")) {
                        VStack(alignment: .leading, spacing: 12) {
                            detailRow("Category", liveTask.category.displayName, icon: "tag.fill")
                            detailRow("Priority", liveTask.priority.displayName, icon: "flag.fill")
                            detailRow("Energy", liveTask.energyContext.displayName, icon: liveTask.energyContext.systemImage)
                            detailRow("Status", liveTask.completed ? "Completed" : "Active", icon: liveTask.completed ? "checkmark.circle.fill" : "circle")
                        }
                    }

                    if !liveTask.completed {
                        PrimaryButton(title: "Focus on This", icon: "timer") {
                            viewModel.focusOnTask(liveTask)
                        }
                        PrimaryButton(title: "Mark Complete", icon: "checkmark") {
                            viewModel.completeTask(liveTask)
                        }
                    }

                    SecondaryButton(title: "Edit Task", icon: "pencil") {
                        showEditSheet = true
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .clearScrollBackground()
        }
        .navigationTitle("Task Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color("AppBackground"), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .sheet(isPresented: $showEditSheet) {
            TaskFormSheet(mode: .edit(liveTask)) { title, category, priority, energy in
                viewModel.updateTask(liveTask, title: title, category: category, priority: priority, energy: energy)
            }
        }
    }

    private func detailRow(_ label: String, _ value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            IconCircle(systemImage: icon, size: 36, iconSize: .caption, fill: Color("AppAccent"))
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
            }
            Spacer()
        }
    }
}

enum TaskFormMode {
    case add
    case edit(TaskItem)

    var title: String {
        switch self {
        case .add: return "Add Task"
        case .edit: return "Edit Task"
        }
    }

    var initialTitle: String {
        switch self {
        case .add: return ""
        case .edit(let task): return task.title
        }
    }

    var initialCategory: TaskCategory {
        switch self {
        case .add: return .work
        case .edit(let task): return task.category
        }
    }

    var initialPriority: TaskPriority {
        switch self {
        case .add: return .medium
        case .edit(let task): return task.priority
        }
    }

    var initialEnergy: EnergyContext {
        switch self {
        case .add: return EnergyContext.suggested()
        case .edit(let task): return task.energyContext
        }
    }
}

struct TaskFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    let mode: TaskFormMode
    let onSave: (String, TaskCategory, TaskPriority, EnergyContext) -> Bool

    @State private var title: String
    @State private var category: TaskCategory
    @State private var priority: TaskPriority
    @State private var energy: EnergyContext
    @State private var errorMessage: String?
    @State private var shakeField = false

    init(mode: TaskFormMode, onSave: @escaping (String, TaskCategory, TaskPriority, EnergyContext) -> Bool) {
        self.mode = mode
        self.onSave = onSave
        _title = State(initialValue: mode.initialTitle)
        _category = State(initialValue: mode.initialCategory)
        _priority = State(initialValue: mode.initialPriority)
        _energy = State(initialValue: mode.initialEnergy)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color("AppBackground").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        formField("Title") {
                            TextField("Task title", text: $title)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .modifier(ShakeEffect(shakes: shakeField ? 1 : 0))
                        }
                        if let errorMessage {
                            Text(errorMessage).font(.caption).foregroundStyle(.red)
                        }
                        formField("Category") {
                            Picker("Category", selection: $category) {
                                ForEach(TaskCategory.allCases) { cat in
                                    Text(cat.displayName).tag(cat)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                        formField("Priority") {
                            Picker("Priority", selection: $priority) {
                                ForEach(TaskPriority.allCases) { pri in
                                    Text(pri.displayName).tag(pri)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                        formField("Energy / Context") {
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                ForEach(EnergyContext.allCases) { ctx in
                                    Button {
                                        FeedbackService.lightTap()
                                        energy = ctx
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: ctx.systemImage)
                                            Text(ctx.displayName)
                                                .lineLimit(1)
                                                .minimumScaleFactor(0.7)
                                        }
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(energy == ctx ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background {
                                            if energy == ctx {
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(DepthStyle.primaryGradient())
                                            } else {
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(DepthStyle.surfaceGradient())
                                            }
                                        }
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        FeedbackService.lightTap()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if onSave(title, category, priority, energy) {
                            dismiss()
                        } else {
                            FeedbackService.warning()
                            errorMessage = "Please enter a task title."
                            withAnimation(.default) { shakeField = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { shakeField = false }
                        }
                    }
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .presentationDetents([.medium, .large])
    }

    private func formField<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))
            content()
                .padding(14)
                .depthInset(cornerRadius: 14)
        }
    }
}
