import SwiftUI

// MARK: - Primitives

struct IconCircle: View {
    let systemImage: String
    var size: CGFloat = 44
    var iconSize: Font = .body
    var fill: Color = Color("AppPrimary")
    var foreground: Color = Color("AppTextPrimary")

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [fill.opacity(0.35), fill.opacity(0.12)],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.5
                    )
                )
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [fill.opacity(0.55), fill.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            Image(systemName: systemImage)
                .font(iconSize.weight(.semibold))
                .foregroundStyle(foreground)
        }
        .frame(width: size, height: size)
        .compositingGroup()
    }
}

struct EnergyBadge: View {
    let context: EnergyContext
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: context.systemImage)
                .font(compact ? .caption2 : .caption)
            if !compact {
                Text(context.displayName)
                    .font(.caption.weight(.medium))
                    .lineLimit(1)
            }
        }
        .foregroundStyle(Color("AppAccent"))
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 4 : 6)
        .background(DepthStyle.accentSoftGradient())
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color("AppAccent").opacity(0.25), lineWidth: 1))
    }
}

struct CategoryChip: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .foregroundStyle(Color("AppTextPrimary"))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Color("AppBackground").opacity(0.65))
            .clipShape(Capsule())
    }
}

struct PriorityRail: View {
    let priority: TaskPriority

    private var color: Color {
        switch priority {
        case .low: return Color("AppTextSecondary")
        case .medium: return Color("AppAccent")
        case .high: return Color("AppPrimary")
        }
    }

    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(
                LinearGradient(
                    colors: [color, color.opacity(0.5)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 4)
    }
}

struct StatTile: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            IconCircle(systemImage: icon, size: 36, iconSize: .caption, fill: Color("AppAccent"))
            Text(value)
                .font(.title3.weight(.bold))
                .foregroundStyle(Color("AppTextPrimary"))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .depthInset(cornerRadius: 14)
    }
}

struct SectionTitle: View {
    let title: String
    var subtitle: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(Color("AppTextPrimary"))
            if let subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AppCard<Content: View>: View {
    var accent: Color?
    @ViewBuilder let content: Content

    var body: some View {
        HStack(spacing: 0) {
            if let accent {
                RoundedRectangle(cornerRadius: 3)
                    .fill(accent)
                    .frame(width: 4)
                    .padding(.vertical, 12)
            }
            content
                .padding(16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                DepthStyle.surfaceGradient()
                if let accent {
                    HStack {
                        LinearGradient(
                            colors: [accent.opacity(0.35), accent.opacity(0)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: 48)
                        Spacer(minLength: 0)
                    }
                }
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: DepthStyle.Radius.card))
        .depthBorder(cornerRadius: DepthStyle.Radius.card)
        .depthShadow(.card)
    }
}

struct PrimaryButton: View {
    let title: String
    var icon: String?
    var disabled: Bool = false
    let action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button {
            FeedbackService.lightTap()
            action()
        } label: {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .font(.headline)
            .foregroundStyle(Color("AppTextPrimary"))
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background {
                Group {
                    if disabled {
                        RoundedRectangle(cornerRadius: DepthStyle.Radius.button)
                            .fill(Color("AppSurface"))
                    } else {
                        RoundedRectangle(cornerRadius: DepthStyle.Radius.button)
                            .fill(DepthStyle.primaryGradient())
                            .overlay(
                                RoundedRectangle(cornerRadius: DepthStyle.Radius.button)
                                    .stroke(Color("AppTextPrimary").opacity(0.18), lineWidth: 1)
                            )
                    }
                }
            }
            .depthShadow(disabled ? .low : .raised)
            .scaleEffect(pressed ? 0.97 : 1)
        }
        .buttonStyle(.plain)
        .disabled(disabled)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in pressed = true }
                .onEnded { _ in pressed = false }
        )
    }
}

struct SecondaryButton: View {
    let title: String
    var icon: String?
    let action: () -> Void

    var body: some View {
        Button {
            FeedbackService.lightTap()
            action()
        } label: {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color("AppTextPrimary"))
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .depthSurface(cornerRadius: DepthStyle.Radius.button, elevation: .low)
        }
        .buttonStyle(.plain)
    }
}

struct InsightBanner: View {
    let icon: String
    let message: String
    var tint: Color = Color("AppAccent")

    var body: some View {
        AppCard(accent: tint) {
            HStack(spacing: 14) {
                IconCircle(systemImage: icon, fill: tint)
                Text(message)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
        }
    }
}

struct FilterChipBar: View {
  @Binding var selected: EnergyContext?
  let onSelect: (EnergyContext?) -> Void

  var body: some View {
    ScrollView(.horizontal, showsIndicators: false) {
      HStack(spacing: 8) {
        chip("All", isOn: selected == nil) { onSelect(nil) }
        ForEach(EnergyContext.allCases) { ctx in
          chip(ctx.displayName, isOn: selected == ctx) { onSelect(ctx) }
        }
      }
      .padding(.horizontal, 2)
    }
  }

  private func chip(_ title: String, isOn: Bool, action: @escaping () -> Void) -> some View {
    Button {
      FeedbackService.lightTap()
      action()
    } label: {
      Text(title)
        .font(.caption.weight(.semibold))
        .foregroundStyle(isOn ? Color("AppTextPrimary") : Color("AppTextSecondary"))
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background {
            if isOn {
                RoundedRectangle(cornerRadius: DepthStyle.Radius.pill)
                    .fill(DepthStyle.primaryGradient())
            } else {
                RoundedRectangle(cornerRadius: DepthStyle.Radius.pill)
                    .fill(DepthStyle.surfaceGradient())
            }
        }
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color("AppTextSecondary").opacity(isOn ? 0 : 0.12), lineWidth: 1))
        .depthShadow(isOn ? .low : .low, enabled: isOn)
    }
    .buttonStyle(.plain)
  }
}

// MARK: - Task Cell

struct TaskCell: View {
    let task: TaskItem
    var isPulsing: Bool = false
    var showChevron: Bool = true
    var onFocus: (() -> Void)?

    var body: some View {
        AppCard(accent: priorityColor) {
            HStack(spacing: 12) {
                completionOrb

                VStack(alignment: .leading, spacing: 8) {
                    Text(task.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .strikethrough(task.completed)
                        .lineLimit(2)

                    HStack(spacing: 6) {
                        CategoryChip(title: task.category.displayName)
                        EnergyBadge(context: task.energyContext, compact: true)
                        Text(task.priority.displayName)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }

                Spacer(minLength: 0)

                VStack(spacing: 8) {
                    if let onFocus, !task.completed {
                        Button {
                            FeedbackService.lightTap()
                            onFocus()
                        } label: {
                            IconCircle(systemImage: "timer", size: 36, iconSize: .caption, fill: Color("AppPrimary"))
                        }
                        .buttonStyle(.plain)
                    }
                    if showChevron {
                        Image(systemName: task.completed ? "checkmark.seal.fill" : "chevron.right")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(task.completed ? Color("AppAccent") : Color("AppTextSecondary"))
                    }
                }
            }
        }
        .background(isPulsing ? Color("AppAccent").opacity(0.18) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .animation(.easeInOut(duration: 0.35), value: isPulsing)
    }

    private var completionOrb: some View {
        ZStack {
            Circle()
                .stroke(priorityColor.opacity(0.5), lineWidth: 2)
                .frame(width: 28, height: 28)
            if task.completed {
                Circle()
                    .fill(Color("AppAccent"))
                    .frame(width: 28, height: 28)
                Image(systemName: "checkmark")
                    .font(.caption2.bold())
                    .foregroundStyle(Color("AppTextPrimary"))
            }
        }
    }

    private var priorityColor: Color {
        switch task.priority {
        case .low: return Color("AppTextSecondary")
        case .medium: return Color("AppAccent")
        case .high: return Color("AppPrimary")
        }
    }
}

// MARK: - Time Block Cell

struct TimeBlockCell: View {
    let block: TimeBlock
    let tasks: [TaskItem]
    var onStart: () -> Void
    var taskFocus: (TaskItem) -> Void
    var taskProvider: (TaskItem) -> NSItemProvider

    var body: some View {
        AppCard(accent: block.isCompleted ? Color("AppAccent") : Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 14) {
                header
                taskArea
                PrimaryButton(title: block.isCompleted ? "Completed" : "Start Block", icon: "play.fill", disabled: block.isCompleted, action: onStart)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(block.timeRangeLabel)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color("AppAccent"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color("AppAccent").opacity(0.12))
                    .clipShape(Capsule())
                Text(block.label)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                HStack(spacing: 8) {
                    EnergyBadge(context: block.energyContext)
                    Text("\(block.durationMinutes) min")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            Spacer()
            ZStack {
                Circle()
                    .stroke(Color("AppBackground"), lineWidth: 6)
                    .frame(width: 48, height: 48)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color("AppAccent"), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: 48, height: 48)
                    .rotationEffect(.degrees(-90))
                Text("\(tasks.filter { $0.completed }.count)/\(max(tasks.count, 1))")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))
            }
        }
    }

    private var progress: Double {
        guard !tasks.isEmpty else { return 0 }
        return Double(tasks.filter(\.completed).count) / Double(tasks.count)
    }

    @ViewBuilder
    private var taskArea: some View {
        if tasks.isEmpty {
            DropZoneView(text: "Drag tasks here")
        } else {
            VStack(spacing: 8) {
                ForEach(tasks) { task in
                    TaskDragCell(task: task, onFocus: { taskFocus(task) })
                        .onDrag { taskProvider(task) }
                }
            }
        }
    }
}

struct TaskDragCell: View {
    let task: TaskItem
    var onFocus: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "line.3.horizontal")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color("AppTextSecondary").opacity(0.7))
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(2)
                EnergyBadge(context: task.energyContext, compact: true)
            }
            Spacer(minLength: 0)
            if !task.completed {
                Button(action: onFocus) {
                    IconCircle(systemImage: "timer", size: 32, iconSize: .caption2, fill: Color("AppPrimary"))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .depthInset(cornerRadius: 12)
    }
}

struct DropZoneView: View {
    let text: String

    var body: some View {
        HStack {
            Spacer()
            VStack(spacing: 8) {
                Image(systemName: "arrow.down.doc")
                    .font(.title3)
                    .foregroundStyle(Color("AppTextSecondary").opacity(0.6))
                Text(text)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(.vertical, 20)
            Spacer()
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(DepthStyle.accentSoftGradient())
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6, 6]))
                        .foregroundStyle(Color("AppAccent").opacity(0.4))
                )
        )
    }
}

// MARK: - Habit Cell

struct HabitCell: View {
    let habit: HabitItem
    let progress: Double
    let completedToday: Bool
    let isCycle: Bool
    var isPulsing: Bool = false
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            AppCard(accent: completedToday ? Color("AppAccent") : Color("AppPrimary")) {
                HStack(spacing: 14) {
                    progressRing
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(habit.title)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Color("AppTextPrimary"))
                                .lineLimit(2)
                            Spacer()
                            if isCycle {
                                Text("AUTO")
                                    .font(.caption2.weight(.heavy))
                                    .foregroundStyle(Color("AppPrimary"))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color("AppPrimary").opacity(0.18))
                                    .clipShape(Capsule())
                            }
                        }
                        HStack(spacing: 12) {
                            Label("\(habit.streak) day streak", systemImage: "flame.fill")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color("AppAccent"))
                            Text(isCycle ? habit.cycleType.displayName : habit.frequency.displayName)
                                .font(.caption)
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color("AppBackground"))
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color("AppAccent"), Color("AppPrimary")],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: geo.size.width * progress)
                            }
                        }
                        .frame(height: 6)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .background(isPulsing ? Color("AppAccent").opacity(0.15) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .animation(.easeInOut(duration: 0.35), value: isPulsing)
    }

    private var progressRing: some View {
        ZStack {
            Circle()
                .stroke(Color("AppBackground"), lineWidth: 4)
                .frame(width: 44, height: 44)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color("AppAccent"), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: 44, height: 44)
                .rotationEffect(.degrees(-90))
            Image(systemName: completedToday ? "checkmark" : "circle")
                .font(.caption.weight(.bold))
                .foregroundStyle(completedToday ? Color("AppAccent") : Color("AppTextSecondary"))
        }
    }
}

// MARK: - Focus Session Cell

struct FocusSessionCell: View {
    let session: FocusSessionRecord

    var body: some View {
        HStack(spacing: 12) {
            IconCircle(systemImage: "clock.fill", size: 40, iconSize: .caption, fill: Color("AppAccent"))
            VStack(alignment: .leading, spacing: 4) {
                Text(session.displayLabel)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .lineLimit(2)
                if let category = session.categoryRaw {
                    Text(category.capitalized)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            }
            Spacer()
            Text(shortDate(session.date))
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
        }
        .padding(12)
        .depthInset(cornerRadius: 12)
    }

    private func shortDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: date)
    }
}

// MARK: - Settings Cell

struct SettingsCell: View {
    let title: String
    let icon: String
    var destructive: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            FeedbackService.lightTap()
            action()
        } label: {
            HStack(spacing: 14) {
                IconCircle(
                    systemImage: icon,
                    size: 40,
                    iconSize: .subheadline,
                    fill: destructive ? Color.red : Color("AppPrimary")
                )
                Text(title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(destructive ? Color.red : Color("AppTextPrimary"))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
        .frame(minHeight: 56)
    }
}

// MARK: - Achievement Cell

struct AchievementCell: View {
    let achievement: AchievementDefinition
    let unlocked: Bool

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(
                        unlocked
                            ? RadialGradient(
                                colors: [Color("AppAccent").opacity(0.35), Color("AppAccent").opacity(0.08)],
                                center: .center,
                                startRadius: 0,
                                endRadius: 30
                              )
                            : RadialGradient(
                                colors: [Color("AppBackground"), Color("AppSurface")],
                                center: .center,
                                startRadius: 0,
                                endRadius: 30
                              )
                    )
                    .frame(width: 52, height: 52)
                Image(systemName: achievement.systemImage)
                    .font(.title2)
                    .foregroundStyle(unlocked ? Color("AppAccent") : Color("AppTextSecondary").opacity(0.45))
            }
            Text(achievement.title)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color("AppTextPrimary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            Text(achievement.description)
                .font(.caption2)
                .foregroundStyle(Color("AppTextSecondary"))
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 148)
        .depthSurface(cornerRadius: 16, elevation: unlocked ? .card : .low)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(unlocked ? Color("AppAccent").opacity(0.4) : Color.clear, lineWidth: 1)
        )
        .opacity(unlocked ? 1 : 0.65)
    }
}

// MARK: - Snapshot Cell

struct SnapshotCell: View {
    let snapshot: WeeklySnapshot
    let onExport: () -> Void

    var body: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 10) {
                Text(snapshot.weekLabel)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))
                HStack(spacing: 12) {
                    miniStat("\(snapshot.tasksCompleted)", "Tasks")
                    miniStat("\(snapshot.focusMinutes)", "Min")
                    miniStat("\(snapshot.habitsKept)", "Habits")
                }
                Text(snapshot.topPriority)
                    .font(.caption)
                    .foregroundStyle(Color("AppAccent"))
                    .lineLimit(2)
                Button(action: onExport) {
                    Label("Export snapshot", systemImage: "square.and.arrow.up")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color("AppPrimary"))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func miniStat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.subheadline.weight(.bold)).foregroundStyle(Color("AppTextPrimary"))
            Text(label).font(.caption2).foregroundStyle(Color("AppTextSecondary"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .depthInset(cornerRadius: 10)
    }
}

// MARK: - Carry Over Cell

struct CarryOverTaskCell: View {
    let task: TaskItem
    let onMove: () -> Void
    let onComplete: () -> Void
    let onSnooze: () -> Void

    var body: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 12) {
                    PriorityRail(priority: task.priority)
                        .frame(height: 36)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(task.title)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .lineLimit(3)
                        EnergyBadge(context: task.energyContext, compact: true)
                    }
                }
                HStack(spacing: 8) {
                    compactAction("Today", icon: "arrow.right.circle", fill: Color("AppPrimary"), action: onMove)
                    compactAction("Done", icon: "checkmark", fill: Color("AppAccent"), action: onComplete)
                    compactAction("Snooze", icon: "moon.zzz", fill: Color("AppSurface"), action: onSnooze)
                }
            }
        }
    }

    private func compactAction(_ title: String, icon: String, fill: Color, action: @escaping () -> Void) -> some View {
        Button {
            FeedbackService.lightTap()
            action()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .foregroundStyle(Color("AppTextPrimary"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
