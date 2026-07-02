import Combine
import Foundation

enum AppTabRoute: Int, Codable {
    case home = 0
    case plan = 1
    case focusHabits = 2
    case review = 3
    case settings = 4
}

@MainActor
final class AppStorage: ObservableObject {
    static let shared = AppStorage()

    private enum Keys {
        static let hasSeenOnboarding = "hasSeenOnboarding"
        static let tasksCompleted = "tasksCompleted"
        static let focusSessionsCompleted = "focusSessionsCompleted"
        static let habitCheckIns = "habitCheckIns"
        static let longestStreak = "longestStreak"
        static let totalFocusMinutes = "totalFocusMinutes"
        static let totalSessionsCompleted = "totalSessionsCompleted"
        static let totalMinutesUsed = "totalMinutesUsed"
        static let streakDays = "streakDays"
        static let lastActivityDate = "lastActivityDate"
        static let achievementsUnlocked = "achievementsUnlocked"
        static let tasks = "tasks"
        static let currentTaskId = "currentTaskId"
        static let sessionDurationMin = "sessionDurationMin"
        static let breakDurationMin = "breakDurationMin"
        static let completedSessionsToday = "completedSessionsToday"
        static let totalCompletedSessions = "totalCompletedSessions"
        static let focusHistory = "focusHistory"
        static let habits = "habits"
        static let habitsSelectedView = "habitsSelectedView"
        static let lastSessionDay = "lastSessionDay"
        static let timeBlocks = "timeBlocks"
        static let blocksDateKey = "blocksDateKey"
        static let weeklySnapshots = "weeklySnapshots"
        static let lastCarryOverPromptDateKey = "lastCarryOverPromptDateKey"
        static let dayPlanClosedDateKeys = "dayPlanClosedDateKeys"
        static let cycleHabitsSeeded = "cycleHabitsSeeded"
        static let activeFocusContext = "activeFocusContext"
        static let pendingWrapUpBlockId = "pendingWrapUpBlockId"
        static let taskContextFilter = "taskContextFilter"
    }

    private let defaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let calendar = Calendar.current

    @Published var hasSeenOnboarding: Bool {
        didSet { defaults.set(hasSeenOnboarding, forKey: Keys.hasSeenOnboarding) }
    }

    @Published var tasksCompleted: Int {
        didSet { defaults.set(tasksCompleted, forKey: Keys.tasksCompleted) }
    }

    @Published var focusSessionsCompleted: Int {
        didSet { defaults.set(focusSessionsCompleted, forKey: Keys.focusSessionsCompleted) }
    }

    @Published var habitCheckIns: Int {
        didSet { defaults.set(habitCheckIns, forKey: Keys.habitCheckIns) }
    }

    @Published var longestStreak: Int {
        didSet { defaults.set(longestStreak, forKey: Keys.longestStreak) }
    }

    @Published var totalFocusMinutes: Int {
        didSet { defaults.set(totalFocusMinutes, forKey: Keys.totalFocusMinutes) }
    }

    @Published var totalSessionsCompleted: Int {
        didSet { defaults.set(totalSessionsCompleted, forKey: Keys.totalSessionsCompleted) }
    }

    @Published var totalMinutesUsed: Int {
        didSet { defaults.set(totalMinutesUsed, forKey: Keys.totalMinutesUsed) }
    }

    @Published var streakDays: Int {
        didSet { defaults.set(streakDays, forKey: Keys.streakDays) }
    }

    @Published var lastActivityDate: Date? {
        didSet {
            if let lastActivityDate {
                defaults.set(lastActivityDate.timeIntervalSince1970, forKey: Keys.lastActivityDate)
            } else {
                defaults.removeObject(forKey: Keys.lastActivityDate)
            }
        }
    }

    @Published var achievementsUnlocked: [String: Date] {
        didSet { saveDictionary(achievementsUnlocked, key: Keys.achievementsUnlocked) }
    }

    @Published var tasks: [TaskItem] {
        didSet { saveArray(tasks, key: Keys.tasks) }
    }

    @Published var currentTaskId: String? {
        didSet {
            if let currentTaskId {
                defaults.set(currentTaskId, forKey: Keys.currentTaskId)
            } else {
                defaults.removeObject(forKey: Keys.currentTaskId)
            }
        }
    }

    @Published var sessionDurationMin: Int {
        didSet { defaults.set(sessionDurationMin, forKey: Keys.sessionDurationMin) }
    }

    @Published var breakDurationMin: Int {
        didSet { defaults.set(breakDurationMin, forKey: Keys.breakDurationMin) }
    }

    @Published var completedSessionsToday: Int {
        didSet { defaults.set(completedSessionsToday, forKey: Keys.completedSessionsToday) }
    }

    @Published var totalCompletedSessions: Int {
        didSet { defaults.set(totalCompletedSessions, forKey: Keys.totalCompletedSessions) }
    }

    @Published var focusHistory: [FocusSessionRecord] {
        didSet { saveArray(focusHistory, key: Keys.focusHistory) }
    }

    @Published var habits: [HabitItem] {
        didSet { saveArray(habits, key: Keys.habits) }
    }

    @Published var habitsSelectedView: String {
        didSet { defaults.set(habitsSelectedView, forKey: Keys.habitsSelectedView) }
    }

    @Published var timeBlocks: [TimeBlock] {
        didSet { saveArray(timeBlocks, key: Keys.timeBlocks) }
    }

    @Published var blocksDateKey: String {
        didSet { defaults.set(blocksDateKey, forKey: Keys.blocksDateKey) }
    }

    @Published var weeklySnapshots: [WeeklySnapshot] {
        didSet { saveArray(weeklySnapshots, key: Keys.weeklySnapshots) }
    }

    @Published var lastCarryOverPromptDateKey: String? {
        didSet {
            if let lastCarryOverPromptDateKey {
                defaults.set(lastCarryOverPromptDateKey, forKey: Keys.lastCarryOverPromptDateKey)
            } else {
                defaults.removeObject(forKey: Keys.lastCarryOverPromptDateKey)
            }
        }
    }

    @Published var dayPlanClosedDateKeys: [String] {
        didSet { defaults.set(dayPlanClosedDateKeys, forKey: Keys.dayPlanClosedDateKeys) }
    }

    @Published var taskContextFilter: EnergyContext? {
        didSet {
            if let taskContextFilter {
                defaults.set(taskContextFilter.rawValue, forKey: Keys.taskContextFilter)
            } else {
                defaults.removeObject(forKey: Keys.taskContextFilter)
            }
        }
    }

    @Published var focusLaunchRequest: FocusLaunchRequest?
    @Published var requestedTab: AppTabRoute?
    @Published var showCarryOver = false
    @Published var pendingWrapUpBlockId: String?
    @Published var newlyUnlockedAchievement: AchievementDefinition?

    private var activeFocusContext: FocusLaunchRequest?
    private var achievementQueue: [AchievementDefinition] = []
    private var isShowingAchievement = false

    var todayDateKey: String {
        HabitItem.dateKey(for: Date(), calendar: calendar)
    }

    var yesterdayDateKey: String {
        let yesterday = calendar.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        return HabitItem.dateKey(for: yesterday, calendar: calendar)
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        tasksCompleted = defaults.integer(forKey: Keys.tasksCompleted)
        focusSessionsCompleted = defaults.integer(forKey: Keys.focusSessionsCompleted)
        habitCheckIns = defaults.integer(forKey: Keys.habitCheckIns)
        longestStreak = defaults.integer(forKey: Keys.longestStreak)
        totalFocusMinutes = defaults.integer(forKey: Keys.totalFocusMinutes)
        totalSessionsCompleted = defaults.integer(forKey: Keys.totalSessionsCompleted)
        totalMinutesUsed = defaults.integer(forKey: Keys.totalMinutesUsed)
        streakDays = defaults.integer(forKey: Keys.streakDays)

        if defaults.object(forKey: Keys.lastActivityDate) != nil {
            lastActivityDate = Date(timeIntervalSince1970: defaults.double(forKey: Keys.lastActivityDate))
        } else {
            lastActivityDate = nil
        }

        achievementsUnlocked = Self.loadDictionary(key: Keys.achievementsUnlocked, defaults: defaults)
        tasks = Self.loadArray(key: Keys.tasks, defaults: defaults, decoder: decoder)
        currentTaskId = defaults.string(forKey: Keys.currentTaskId)

        let storedSession = defaults.integer(forKey: Keys.sessionDurationMin)
        sessionDurationMin = storedSession == 0 ? 25 : storedSession
        let storedBreak = defaults.integer(forKey: Keys.breakDurationMin)
        breakDurationMin = storedBreak == 0 ? 5 : storedBreak

        completedSessionsToday = defaults.integer(forKey: Keys.completedSessionsToday)
        totalCompletedSessions = defaults.integer(forKey: Keys.totalCompletedSessions)
        focusHistory = Self.loadArray(key: Keys.focusHistory, defaults: defaults, decoder: decoder)
        habits = Self.loadArray(key: Keys.habits, defaults: defaults, decoder: decoder)
        habitsSelectedView = defaults.string(forKey: Keys.habitsSelectedView) ?? "Today"

        timeBlocks = Self.loadArray(key: Keys.timeBlocks, defaults: defaults, decoder: decoder)
        blocksDateKey = defaults.string(forKey: Keys.blocksDateKey) ?? ""
        weeklySnapshots = Self.loadArray(key: Keys.weeklySnapshots, defaults: defaults, decoder: decoder)
        lastCarryOverPromptDateKey = defaults.string(forKey: Keys.lastCarryOverPromptDateKey)
        dayPlanClosedDateKeys = defaults.stringArray(forKey: Keys.dayPlanClosedDateKeys) ?? []

        if let filterRaw = defaults.string(forKey: Keys.taskContextFilter),
           let filter = EnergyContext(rawValue: filterRaw) {
            taskContextFilter = filter
        } else {
            taskContextFilter = nil
        }

        if let contextData = defaults.data(forKey: Keys.activeFocusContext),
           let context = try? decoder.decode(FocusLaunchRequest.self, from: contextData) {
            activeFocusContext = context
        }

        pendingWrapUpBlockId = defaults.string(forKey: Keys.pendingWrapUpBlockId)

        resetDailySessionsIfNeeded()
        ensureBlocksForToday()
        seedCycleHabitsIfNeeded()
        evaluateCarryOverNeed()
    }

    // MARK: - Daily Plan

    func ensureBlocksForToday() {
        let today = todayDateKey
        guard blocksDateKey != today else { return }

        carryOpenTasksToToday(from: blocksDateKey.isEmpty ? yesterdayDateKey : blocksDateKey)
        timeBlocks = TimeBlock.defaultBlocks(for: today)
        blocksDateKey = today
    }

    func unassignedTasksForToday() -> [TaskItem] {
        tasksForToday().filter { task in
            !task.completed && !timeBlocks.contains(where: { $0.taskIds.contains(task.id) })
        }
    }

    func tasksForToday() -> [TaskItem] {
        tasks.filter { task in
            guard !task.completed else { return task.scheduledDateKey == todayDateKey }
            if let snoozed = task.snoozedUntilDateKey, snoozed > todayDateKey { return false }
            return task.scheduledDateKey == todayDateKey || task.scheduledDateKey < todayDateKey
        }
    }

    func tasks(in block: TimeBlock) -> [TaskItem] {
        block.taskIds.compactMap { id in tasks.first(where: { $0.id == id }) }
    }

    func moveTask(_ taskId: String, toBlockId: String?) {
        guard let taskIndex = tasks.firstIndex(where: { $0.id == taskId }) else { return }

        for blockIndex in timeBlocks.indices {
            timeBlocks[blockIndex].taskIds.removeAll { $0 == taskId }
        }

        tasks[taskIndex].scheduledDateKey = todayDateKey
        tasks[taskIndex].blockId = toBlockId

        if let toBlockId, let blockIndex = timeBlocks.firstIndex(where: { $0.id == toBlockId }) {
            if !timeBlocks[blockIndex].taskIds.contains(taskId) {
                timeBlocks[blockIndex].taskIds.append(taskId)
            }
            if let block = timeBlocks.first(where: { $0.id == toBlockId }) {
                tasks[taskIndex].energyContext = block.energyContext
            }
        }

        registerMeaningfulActivity()
    }

    func startBlock(_ block: TimeBlock, taskId: String? = nil) {
        var request = FocusLaunchRequest(
            taskId: taskId,
            taskTitle: nil,
            blockId: block.id,
            durationMinutes: block.durationMinutes,
            energyContext: block.energyContext
        )

        if let taskId, let task = tasks.first(where: { $0.id == taskId }) {
            request.taskTitle = task.title
            request.energyContext = task.energyContext
            currentTaskId = taskId
        }

        sessionDurationMin = block.durationMinutes
        focusLaunchRequest = request
        requestedTab = .focusHabits
        registerMeaningfulActivity()
        NotificationCenter.default.post(name: .focusLaunchRequested, object: request)
    }

    func startFocus(on task: TaskItem) {
        let duration = sessionDurationMin
        let request = FocusLaunchRequest(
            taskId: task.id,
            taskTitle: task.title,
            blockId: task.blockId,
            durationMinutes: duration,
            energyContext: task.energyContext
        )
        currentTaskId = task.id
        focusLaunchRequest = request
        requestedTab = .focusHabits
        registerMeaningfulActivity()
        NotificationCenter.default.post(name: .focusLaunchRequested, object: request)
    }

    func consumeFocusLaunchRequest() -> FocusLaunchRequest? {
        let request = focusLaunchRequest
        focusLaunchRequest = nil
        if let request {
            activeFocusContext = request
            saveActiveFocusContext()
        }
        return request
    }

    func completeBlockWrapUp(blockId: String, completedTaskIds: [String], carryTaskIds: [String]) {
        for taskId in completedTaskIds {
            completeTask(taskId)
        }

        if let nextBlockIndex = timeBlocks.firstIndex(where: { $0.id == blockId }).map({ $0 + 1 }),
           nextBlockIndex < timeBlocks.count {
            let nextId = timeBlocks[nextBlockIndex].id
            for taskId in carryTaskIds {
                moveTask(taskId, toBlockId: nextId)
            }
        } else {
            for taskId in carryTaskIds {
                moveTask(taskId, toBlockId: nil)
            }
        }

        if let index = timeBlocks.firstIndex(where: { $0.id == blockId }) {
            timeBlocks[index].isCompleted = true
        }

        pendingWrapUpBlockId = nil
        defaults.removeObject(forKey: Keys.pendingWrapUpBlockId)
        activeFocusContext = nil
        defaults.removeObject(forKey: Keys.activeFocusContext)
    }

    func closeDayPlan() {
        if !dayPlanClosedDateKeys.contains(todayDateKey) {
            dayPlanClosedDateKeys.append(todayDateKey)
        }
        completeCycleHabit(type: .endOfDayShutdown)
        registerMeaningfulActivity()
    }

    var isDayPlanClosedToday: Bool {
        dayPlanClosedDateKeys.contains(todayDateKey)
    }

    // MARK: - Carry Over

    var carryOverCandidates: [TaskItem] {
        tasks.filter { task in
            !task.completed && task.scheduledDateKey == yesterdayDateKey
        }
    }

    func evaluateCarryOverNeed() {
        guard hasSeenOnboarding else { return }
        guard lastCarryOverPromptDateKey != todayDateKey else { return }
        showCarryOver = !carryOverCandidates.isEmpty
    }

    func markCarryOverPromptShown() {
        lastCarryOverPromptDateKey = todayDateKey
        showCarryOver = false
    }

    func carryOverTask(_ taskId: String) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        tasks[index].scheduledDateKey = todayDateKey
        tasks[index].snoozedUntilDateKey = nil
        registerMeaningfulActivity()
    }

    func snoozeTask(_ taskId: String) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        tasks[index].snoozedUntilDateKey = todayDateKey
        registerMeaningfulActivity()
    }

    func finishCarryOverFlow() {
        markCarryOverPromptShown()
        completeCycleHabit(type: .startOfDayReview)
    }

    private func carryOpenTasksToToday(from previousKey: String) {
        for index in tasks.indices where !tasks[index].completed && tasks[index].scheduledDateKey == previousKey {
            tasks[index].scheduledDateKey = todayDateKey
        }
    }

    // MARK: - Weekly Review

    var currentWeekKey: String {
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())
        let year = components.yearForWeekOfYear ?? 0
        let week = components.weekOfYear ?? 0
        return String(format: "%04d-W%02d", year, week)
    }

    var currentWeekLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) else {
            return currentWeekKey
        }
        let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart) ?? weekStart
        return "\(formatter.string(from: weekStart)) – \(formatter.string(from: weekEnd))"
    }

    func weekStats() -> (tasks: Int, focusMinutes: Int, habits: Int) {
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) else {
            return (0, 0, 0)
        }
        let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) ?? Date()

        let weekTasks = tasks.filter { $0.completed && $0.createdAt >= weekStart && $0.createdAt < weekEnd }.count
        let weekFocus = focusHistory
            .filter { $0.date >= weekStart && $0.date < weekEnd }
            .reduce(0) { $0 + $1.durationMinutes }

        var habitsKept = 0
        for habit in habits {
            for offset in 0..<7 {
                guard let day = calendar.date(byAdding: .day, value: offset, to: weekStart) else { continue }
                if day >= weekEnd { break }
                if habit.isCompleted(on: day, calendar: calendar) {
                    habitsKept += 1
                }
            }
        }

        return (weekTasks, weekFocus, habitsKept)
    }

    func saveWeeklySnapshot(whatWorked: String, whatBlocked: String, topPriority: String) {
        let stats = weekStats()
        let snapshot = WeeklySnapshot(
            weekKey: currentWeekKey,
            weekLabel: currentWeekLabel,
            tasksCompleted: stats.tasks,
            focusMinutes: stats.focusMinutes,
            habitsKept: stats.habits,
            whatWorked: whatWorked,
            whatBlocked: whatBlocked,
            topPriority: topPriority
        )
        weeklySnapshots.removeAll { $0.weekKey == currentWeekKey }
        weeklySnapshots.insert(snapshot, at: 0)
        completeCycleHabit(type: .weeklyPlanning)
        registerMeaningfulActivity()
        FeedbackService.success()
    }

    // MARK: - Focus stats

    func focusMinutesByCategory() -> [(category: TaskCategory, minutes: Int)] {
        var totals: [TaskCategory: Int] = [:]
        for record in focusHistory {
            guard let raw = record.categoryRaw, let category = TaskCategory(rawValue: raw) else { continue }
            totals[category, default: 0] += record.durationMinutes
        }
        return TaskCategory.allCases.compactMap { category in
            guard let minutes = totals[category], minutes > 0 else { return nil }
            return (category, minutes)
        }
    }

    var tasksCompletedToday: Int {
        tasks.filter { $0.completed && $0.scheduledDateKey == todayDateKey }.count
    }

    var focusMinutesToday: Int {
        focusHistory
            .filter { HabitItem.dateKey(for: $0.date, calendar: calendar) == todayDateKey }
            .reduce(0) { $0 + $1.durationMinutes }
    }

    // MARK: - Cycle habits

    func seedCycleHabitsIfNeeded() {
        guard !defaults.bool(forKey: Keys.cycleHabitsSeeded) else { return }
        for habit in HabitItem.cycleDefaults {
            if !habits.contains(where: { $0.cycleType == habit.cycleType }) {
                habits.append(habit)
            }
        }
        defaults.set(true, forKey: Keys.cycleHabitsSeeded)
    }

    func completeCycleHabit(type: HabitCycleType) {
        guard let index = habits.firstIndex(where: { $0.cycleType == type }) else { return }
        let todayKey = todayDateKey
        guard !habits[index].completedDates.contains(todayKey) else { return }
        habits[index].completedDates.append(todayKey)
        habits[index].streak += 1
        habitCheckIns += 1
        evaluateAchievements()
    }

    // MARK: - Core task/focus/habit

    var totalItemsCount: Int {
        tasks.count + habits.count + focusHistory.count
    }

    func registerMeaningfulActivity() {
        let today = calendar.startOfDay(for: Date())

        if let last = lastActivityDate {
            let lastDay = calendar.startOfDay(for: last)
            let dayDiff = calendar.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if dayDiff == 1 {
                streakDays += 1
            } else if dayDiff > 1 {
                streakDays = 1
            }
        } else {
            streakDays = 1
        }

        lastActivityDate = today
        if streakDays > longestStreak {
            longestStreak = streakDays
        }

        evaluateAchievements()
    }

    func completeTask(_ taskId: String) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId && !$0.completed }) else { return }
        tasks[index].completed = true
        tasksCompleted += 1
        registerMeaningfulActivity()
        evaluateAchievements()
    }

    func addTask(_ task: TaskItem) {
        tasks.insert(task, at: 0)
        registerMeaningfulActivity()
        evaluateAchievements()
    }

    func deleteTask(_ taskId: String) {
        tasks.removeAll { $0.id == taskId }
        for index in timeBlocks.indices {
            timeBlocks[index].taskIds.removeAll { $0 == taskId }
        }
        if currentTaskId == taskId {
            currentTaskId = nil
        }
    }

    func completeFocusSession(durationMinutes: Int, from request: FocusLaunchRequest? = nil) {
        let context = request ?? activeFocusContext
        let record = FocusSessionRecord(
            durationMinutes: durationMinutes,
            taskId: context?.taskId,
            taskTitle: context?.taskTitle,
            categoryRaw: context?.taskId.flatMap { id in tasks.first(where: { $0.id == id })?.category.rawValue },
            energyContextRaw: context?.energyContext?.rawValue,
            blockId: context?.blockId
        )
        focusHistory.insert(record, at: 0)
        focusSessionsCompleted += 1
        totalSessionsCompleted += 1
        totalCompletedSessions += 1
        totalFocusMinutes += durationMinutes
        totalMinutesUsed += durationMinutes

        let todayKey = todayDateKey
        let storedDay = defaults.string(forKey: Keys.lastSessionDay)
        if storedDay != todayKey {
            completedSessionsToday = 1
            defaults.set(todayKey, forKey: Keys.lastSessionDay)
        } else {
            completedSessionsToday += 1
        }

        if let blockId = context?.blockId {
            pendingWrapUpBlockId = blockId
            defaults.set(blockId, forKey: Keys.pendingWrapUpBlockId)
            NotificationCenter.default.post(name: .blockWrapUpRequested, object: blockId)
        }

        registerMeaningfulActivity()
        evaluateAchievements()
    }

    func checkInHabit(_ habitId: String) {
        guard let index = habits.firstIndex(where: { $0.id == habitId }) else { return }
        let todayKey = todayDateKey
        guard !habits[index].completedDates.contains(todayKey) else { return }
        guard habits[index].cycleType == .standard else { return }

        habits[index].completedDates.append(todayKey)
        habits[index].streak += 1
        habitCheckIns += 1
        registerMeaningfulActivity()
        evaluateAchievements()
    }

    func addHabit(_ habit: HabitItem) {
        habits.insert(habit, at: 0)
        registerMeaningfulActivity()
        evaluateAchievements()
    }

    func deleteHabit(_ habitId: String) {
        habits.removeAll { $0.id == habitId }
    }

    func isAchievementUnlocked(_ id: String) -> Bool {
        achievementsUnlocked[id] != nil
    }

    func evaluateAchievements() {
        var unlocked: [AchievementDefinition] = []

        let conditions: [(String, Bool)] = [
            ("first_task", tasksCompleted >= 1),
            ("task_novice", tasksCompleted >= 10),
            ("focus_starter", focusSessionsCompleted >= 1),
            ("habit_tracker", habitCheckIns >= 5),
            ("power_user", tasksCompleted >= 50),
            ("three_day_streak", longestStreak >= 3),
            ("week_long_habit", longestStreak >= 7),
            ("time_invested", totalFocusMinutes >= 60)
        ]

        for (id, met) in conditions where met && !isAchievementUnlocked(id) {
            achievementsUnlocked[id] = Date()
            if let definition = AchievementDefinition.all.first(where: { $0.id == id }) {
                unlocked.append(definition)
            }
        }

        for achievement in unlocked {
            enqueueAchievement(achievement)
        }
    }

    func dismissAchievementBanner() {
        isShowingAchievement = false
        newlyUnlockedAchievement = nil
        showNextAchievementIfNeeded()
    }

    func resetAllData() {
        let domain = Bundle.main.bundleIdentifier ?? ""
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()

        hasSeenOnboarding = false
        tasksCompleted = 0
        focusSessionsCompleted = 0
        habitCheckIns = 0
        longestStreak = 0
        totalFocusMinutes = 0
        totalSessionsCompleted = 0
        totalMinutesUsed = 0
        streakDays = 0
        lastActivityDate = nil
        achievementsUnlocked = [:]
        tasks = []
        currentTaskId = nil
        sessionDurationMin = 25
        breakDurationMin = 5
        completedSessionsToday = 0
        totalCompletedSessions = 0
        focusHistory = []
        habits = []
        habitsSelectedView = "Today"
        timeBlocks = []
        blocksDateKey = ""
        weeklySnapshots = []
        lastCarryOverPromptDateKey = nil
        dayPlanClosedDateKeys = []
        taskContextFilter = nil
        focusLaunchRequest = nil
        requestedTab = nil
        showCarryOver = false
        pendingWrapUpBlockId = nil
        activeFocusContext = nil
        achievementQueue = []
        isShowingAchievement = false
        newlyUnlockedAchievement = nil

        ensureBlocksForToday()
        seedCycleHabitsIfNeeded()
        NotificationCenter.default.post(name: .dataReset, object: nil)
    }

    private func saveActiveFocusContext() {
        guard let activeFocusContext,
              let data = try? encoder.encode(activeFocusContext) else { return }
        defaults.set(data, forKey: Keys.activeFocusContext)
    }

    private func enqueueAchievement(_ achievement: AchievementDefinition) {
        achievementQueue.append(achievement)
        showNextAchievementIfNeeded()
    }

    private func showNextAchievementIfNeeded() {
        guard !isShowingAchievement, let next = achievementQueue.first else { return }
        achievementQueue.removeFirst()
        isShowingAchievement = true
        newlyUnlockedAchievement = next
        FeedbackService.achievementUnlocked()
    }

    private func resetDailySessionsIfNeeded() {
        let todayKey = todayDateKey
        let storedDay = defaults.string(forKey: Keys.lastSessionDay)
        if storedDay != todayKey {
            completedSessionsToday = 0
        }
    }

    private func saveArray<T: Codable>(_ value: [T], key: String) {
        guard let data = try? encoder.encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    private func saveDictionary(_ value: [String: Date], key: String) {
        let raw = value.mapValues { $0.timeIntervalSince1970 }
        guard let data = try? encoder.encode(raw) else { return }
        defaults.set(data, forKey: key)
    }

    private static func loadArray<T: Codable>(key: String, defaults: UserDefaults, decoder: JSONDecoder) -> [T] {
        guard let data = defaults.data(forKey: key),
              let decoded = try? decoder.decode([T].self, from: data) else {
            return []
        }
        return decoded
    }

    private static func loadDictionary(key: String, defaults: UserDefaults) -> [String: Date] {
        guard let data = defaults.data(forKey: key),
              let raw = try? JSONDecoder().decode([String: TimeInterval].self, from: data) else {
            return [:]
        }
        return raw.mapValues { Date(timeIntervalSince1970: $0) }
    }
}
