import SwiftUI

struct HabitsView: View {
    @EnvironmentObject private var storage: AppStorage
    @StateObject private var viewModel = HabitsViewModel()

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 14) {
                Picker("View", selection: Binding(
                    get: { viewModel.selectedView },
                    set: { newValue in
                        FeedbackService.lightTap()
                        storage.habitsSelectedView = newValue
                    }
                )) {
                    Text("Today").tag("Today")
                    Text("Week View").tag("Week View")
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)

                if viewModel.habits.isEmpty {
                    ScrollView {
                        EmptyStateView(
                            systemImage: "calendar.circle",
                            title: "No Habits Yet!",
                            message: "Get started by adding your first habit!"
                        )
                        .padding(.top, 32)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                    .clearScrollBackground()
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(viewModel.habits) { habit in
                                habitCell(habit)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                    .clearScrollBackground()
                }
            }
            .padding(.top, 8)

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    FloatingActionButton(title: "Add Habit", systemImage: "plus") {
                        viewModel.prepareAdd()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            }
        }
        .navigationTitle("Daily Habits")
        .navigationBarTitleDisplayMode(.large)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color("AppBackground"), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear { viewModel.bind(storage: storage) }
        .sheet(isPresented: $viewModel.showAddSheet, onDismiss: { viewModel.editingHabit = nil }) {
            HabitFormSheet(
                habit: viewModel.editingHabit,
                onSave: { title, frequency in
                    viewModel.saveHabit(title: title, frequency: frequency)
                }
            )
        }
    }

    private func habitCell(_ habit: HabitItem) -> some View {
        let isToday = viewModel.selectedView == "Today"
        let progress = isToday ? (habit.isCompleted(on: Date()) ? 1.0 : 0.0) : habit.weekProgress()
        let completedToday = habit.isCompleted(on: Date())
        let isCycle = habit.cycleType != .standard

        return HabitCell(
            habit: habit,
            progress: progress,
            completedToday: completedToday,
            isCycle: isCycle,
            isPulsing: viewModel.pulsingHabitId == habit.id
        ) {
            if isCycle {
                FeedbackService.lightTap()
            } else if isToday && !completedToday {
                viewModel.toggleCheckIn(habit)
            } else {
                FeedbackService.lightTap()
            }
        }
        .contextMenu {
            if habit.cycleType == .standard {
                Button { viewModel.startEdit(habit) } label: {
                    Label("Edit", systemImage: "pencil")
                }
                Button(role: .destructive) { viewModel.deleteHabit(habit) } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
    }
}

struct HabitFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    let habit: HabitItem?
    let onSave: (String, HabitFrequency) -> Bool

    @State private var title: String
    @State private var frequency: HabitFrequency
    @State private var errorMessage: String?
    @State private var shakeField = false

    init(habit: HabitItem?, onSave: @escaping (String, HabitFrequency) -> Bool) {
        self.habit = habit
        self.onSave = onSave
        _title = State(initialValue: habit?.title ?? "")
        _frequency = State(initialValue: habit?.frequency ?? .daily)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color("AppBackground").ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Habit title")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color("AppTextSecondary"))
                            TextField("Habit title", text: $title)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .padding(14)
                                .depthInset(cornerRadius: 14)
                                .modifier(ShakeEffect(shakes: shakeField ? 1 : 0))
                        }
                        if let errorMessage {
                            Text(errorMessage).font(.caption).foregroundStyle(.red)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Frequency")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color("AppTextSecondary"))
                            Picker("Frequency", selection: $frequency) {
                                ForEach(HabitFrequency.allCases) { freq in
                                    Text(freq.displayName).tag(freq)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle(habit == nil ? "Add Habit" : "Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { FeedbackService.lightTap(); dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if onSave(title, frequency) {
                            dismiss()
                        } else {
                            FeedbackService.warning()
                            errorMessage = "Please enter a habit title."
                            withAnimation(.default) { shakeField = true }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { shakeField = false }
                        }
                    }
                }
            }
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .presentationDetents([.medium])
    }
}
