import SwiftUI

// MARK: - Hero

struct HomeHeroWidget: View {
    let greeting: String
    let date: String
    let streak: Int

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image("HomeHero")
                .resizable()
                .scaledToFill()
                .frame(height: 180)
                .clipped()

            LinearGradient(
                colors: [Color.clear, Color("AppBackground").opacity(0.85)],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 8) {
                Text(greeting)
                    .font(.title.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                Text(date)
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))
                if streak > 0 {
                    Label("\(streak) day streak", systemImage: "flame.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color("AppAccent"))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color("AppBackground").opacity(0.55))
                        .clipShape(Capsule())
                }
            }
            .padding(18)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 180)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .depthBorder(cornerRadius: 20)
        .compositingGroup()
        .depthShadow(.raised)
    }
}

// MARK: - Stats strip

struct HomeStatsWidget: View {
    let tasksDone: Int
    let focusMin: Int
    let openTasks: Int
    let habitsDone: Int
    let habitsTotal: Int

    var body: some View {
        HStack(spacing: 8) {
            miniStat("\(tasksDone)", "Done", "checkmark.circle.fill")
            miniStat("\(focusMin)", "Focus", "timer")
            miniStat("\(openTasks)", "Open", "tray")
            miniStat("\(habitsDone)/\(habitsTotal)", "Habits", "calendar")
        }
    }

    private func miniStat(_ value: String, _ label: String, _ icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color("AppAccent"))
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Color("AppTextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .depthSurface(cornerRadius: 14, elevation: .low)
    }
}

// MARK: - Quick actions

struct HomeQuickActionsWidget: View {
    let onPlan: () -> Void
    let onFocus: () -> Void
    let onReview: () -> Void
    let onAddTask: () -> Void

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Quick Actions")
            LazyVGrid(columns: columns, spacing: 10) {
                actionTile("Daily Plan", icon: "calendar.day.timeline.left", color: Color("AppPrimary"), action: onPlan)
                actionTile("Start Focus", icon: "play.fill", color: Color("AppAccent"), action: onFocus)
                actionTile("Weekly Review", icon: "chart.bar.doc.horizontal", color: Color("AppSurface"), action: onReview)
                actionTile("Add Task", icon: "plus", color: Color("AppSurface"), action: onAddTask)
            }
        }
    }

    private func actionTile(_ title: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button {
            FeedbackService.lightTap()
            action()
        } label: {
            HStack(spacing: 10) {
                IconCircle(systemImage: icon, size: 40, iconSize: .subheadline, fill: color == Color("AppSurface") ? Color("AppPrimary") : color)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 64)
            .depthSurface(cornerRadius: 16, elevation: .low)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Focus widget

struct HomeFocusWidget: View {
    let minutesToday: Int
    let sessionGoal: Int
    let onStart: () -> Void

    private var progress: Double {
        guard sessionGoal > 0 else { return 0 }
        return min(Double(minutesToday) / Double(sessionGoal), 1.0)
    }

    var body: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    SectionTitle(title: "Focus Today")
                    Spacer()
                    Image("WidgetFocus")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 52, height: 52)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .stroke(Color("AppBackground"), lineWidth: 6)
                            .frame(width: 56, height: 56)
                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(
                                LinearGradient(
                                    colors: [Color("AppAccent"), Color("AppPrimary")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 6, lineCap: .round)
                            )
                            .frame(width: 56, height: 56)
                            .rotationEffect(.degrees(-90))
                        Text("\(minutesToday)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(Color("AppTextPrimary"))
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(minutesToday) of \(sessionGoal) min")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text("Deep work progress")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }

                Button {
                    FeedbackService.mediumTap()
                    onStart()
                } label: {
                    Text("Start Session")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(DepthStyle.primaryGradient())
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color("AppTextPrimary").opacity(0.15), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Habits widget

struct HomeHabitsWidget: View {
    let habits: [HabitItem]
    let completedCount: Int
    let onOpen: () -> Void

    var body: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    SectionTitle(title: "Habits", subtitle: "\(completedCount)/\(habits.count) today")
                    Spacer()
                    Image("WidgetHabits")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 52, height: 52)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                if habits.isEmpty {
                    Text("Add habits to track your routine")
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(habits) { habit in
                                habitChip(habit)
                            }
                        }
                    }
                }

                Button {
                    FeedbackService.lightTap()
                    onOpen()
                } label: {
                    Text("Open Habits")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color("AppAccent"))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func habitChip(_ habit: HabitItem) -> some View {
        let done = habit.isCompleted(on: Date())
        return VStack(spacing: 6) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(done ? Color("AppAccent") : Color("AppTextSecondary"))
            Text(habit.title)
                .font(.caption2.weight(.medium))
                .foregroundStyle(Color("AppTextPrimary"))
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 64)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 6)
        .depthInset(cornerRadius: 12)
    }
}

// MARK: - Next block widget

struct HomeNextBlockWidget: View {
    let block: TimeBlock?
    let tasks: [TaskItem]
    let onStart: () -> Void
    let onOpenPlan: () -> Void

    var body: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle(
                    title: block == nil ? "No blocks left" : "Up Next",
                    subtitle: block?.timeRangeLabel ?? "Plan your day"
                )

                if let block {
                    Text(block.label)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    EnergyBadge(context: block.energyContext)

                    if tasks.isEmpty {
                        Text("No tasks in this block yet")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    } else {
                        ForEach(tasks.prefix(2)) { task in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(Color("AppAccent"))
                                    .frame(width: 6, height: 6)
                                Text(task.title)
                                    .font(.caption)
                                    .foregroundStyle(Color("AppTextPrimary"))
                                    .lineLimit(1)
                            }
                        }
                        if tasks.count > 2 {
                            Text("+\(tasks.count - 2) more")
                                .font(.caption2)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                    }

                    PrimaryButton(title: "Start Block", icon: "play.fill", action: onStart)
                } else {
                    SecondaryButton(title: "Open Daily Plan", icon: "calendar") {
                        onOpenPlan()
                    }
                }
            }
        }
    }
}

// MARK: - Tasks preview

struct HomeTasksWidget: View {
    let tasks: [TaskItem]
    let onOpenPlan: () -> Void
    let onFocus: (TaskItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "Upcoming Tasks", subtitle: tasks.isEmpty ? "All clear" : "\(tasks.count) shown")
            if tasks.isEmpty {
                EmptyStateView(
                    systemImage: "checkmark.seal.fill",
                    title: "You're on track",
                    message: "No open tasks right now. Add one or start a focus session."
                )
            } else {
                ForEach(tasks) { task in
                    TaskCell(task: task, showChevron: false, onFocus: { onFocus(task) })
                }
            }
            if !tasks.isEmpty {
                SecondaryButton(title: "View Daily Plan", icon: "arrow.right") {
                    onOpenPlan()
                }
            }
        }
    }
}

// MARK: - Achievements mini

struct HomeAchievementsWidget: View {
    let unlocked: Int
    let total: Int
    let onOpen: () -> Void

    var body: some View {
        AppCard(accent: Color("AppAccent")) {
            HStack(spacing: 14) {
                IconCircle(systemImage: "star.fill", size: 48, fill: Color("AppAccent"))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Achievements")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text("\(unlocked) of \(total) unlocked")
                        .font(.subheadline)
                        .foregroundStyle(Color("AppTextSecondary"))
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color("AppBackground"))
                            Capsule()
                                .fill(Color("AppAccent"))
                                .frame(width: geo.size.width * (total > 0 ? Double(unlocked) / Double(total) : 0))
                        }
                    }
                    .frame(height: 6)
                }
                Spacer()
                Button {
                    FeedbackService.lightTap()
                    onOpen()
                } label: {
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color("AppPrimary"))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Insight

struct HomeInsightWidget: View {
    let context: EnergyContext
    let message: String

    var body: some View {
        InsightBanner(icon: context.systemImage, message: message, tint: Color("AppAccent"))
    }
}
