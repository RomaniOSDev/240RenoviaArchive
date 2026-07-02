import Combine
import Foundation
import SwiftUI

enum FocusPhase: String {
    case idle
    case focus
    case breakTime
    case paused
}

@MainActor
final class FocusSessionViewModel: ObservableObject {
    @Published var phase: FocusPhase = .idle
    @Published var remainingSeconds: Int = 0
    @Published var totalSeconds: Int = 0
    @Published var showBreakBanner = false
    @Published var showFocusBanner = false
    @Published var fadeOutProgress = false
    @Published var showSuccessCheckmark = false
    @Published var linkedTaskTitle: String?
    @Published var linkedEnergyContext: EnergyContext?

    private var storage: AppStorage?
    private var timerCancellable: AnyCancellable?
    private var isSceneActive = true
    private var pausedFromPhase: FocusPhase = .focus
    private var activeLaunchRequest: FocusLaunchRequest?

    func bind(storage: AppStorage) {
        self.storage = storage
        resetToFocusDuration()
        applyPendingLaunchIfNeeded()
    }

    var sessionDuration: Int {
        storage?.sessionDurationMin ?? 25
    }

    var breakDuration: Int {
        storage?.breakDurationMin ?? 5
    }

    var hasHistory: Bool {
        !(storage?.focusHistory.isEmpty ?? true)
    }

    var recentSessions: [FocusSessionRecord] {
        Array((storage?.focusHistory ?? []).prefix(7))
    }

    var categoryStats: [(category: TaskCategory, minutes: Int)] {
        storage?.focusMinutesByCategory() ?? []
    }

    func applyPendingLaunchIfNeeded() {
        guard let storage, let request = storage.consumeFocusLaunchRequest() else { return }
        activeLaunchRequest = request
        linkedTaskTitle = request.taskTitle
        linkedEnergyContext = request.energyContext
        storage.sessionDurationMin = request.durationMinutes
        resetToFocusDuration()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.beginFocus()
        }
    }

    func setSceneActive(_ active: Bool) {
        isSceneActive = active
        if active, phase == .focus || phase == .breakTime {
            startTimer()
        } else {
            stopTimer()
        }
    }

    func updateSessionDuration(_ minutes: Double) {
        guard phase == .idle else { return }
        storage?.sessionDurationMin = Int(minutes)
        resetToFocusDuration()
        FeedbackService.tick()
    }

    func updateBreakDuration(_ minutes: Double) {
        guard phase == .idle else { return }
        storage?.breakDurationMin = Int(minutes)
        FeedbackService.tick()
    }

    func beginFocus() {
        guard phase == .idle else { return }
        FeedbackService.mediumTap()
        phase = .focus
        totalSeconds = sessionDuration * 60
        remainingSeconds = totalSeconds
        startTimer()
    }

    func pause() {
        guard phase == .focus || phase == .breakTime else { return }
        FeedbackService.lightTap()
        pausedFromPhase = phase
        phase = .paused
        stopTimer()
    }

    func resumeFromPaused() {
        guard phase == .paused else { return }
        FeedbackService.lightTap()
        phase = pausedFromPhase
        startTimer()
    }

    func reset() {
        FeedbackService.lightTap()
        stopTimer()
        phase = .idle
        fadeOutProgress = false
        showBreakBanner = false
        showFocusBanner = false
        activeLaunchRequest = nil
        linkedTaskTitle = nil
        linkedEnergyContext = nil
        resetToFocusDuration()
    }

    func formattedTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", minutes, secs)
    }

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return 1.0 - (Double(remainingSeconds) / Double(totalSeconds))
    }

    private func resetToFocusDuration() {
        totalSeconds = sessionDuration * 60
        remainingSeconds = totalSeconds
    }

    private func startTimer() {
        stopTimer()
        guard isSceneActive else { return }

        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    private func tick() {
        guard remainingSeconds > 0 else {
            completeCurrentPhase()
            return
        }
        remainingSeconds -= 1
    }

    private func completeCurrentPhase() {
        stopTimer()

        if phase == .focus {
            storage?.completeFocusSession(durationMinutes: sessionDuration, from: activeLaunchRequest)
            FeedbackService.focusComplete()
            FeedbackService.success()
            fadeOutProgress = true
            showSuccessCheckmark = true

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                self.fadeOutProgress = false
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.showSuccessCheckmark = false
            }

            phase = .breakTime
            pausedFromPhase = .breakTime
            totalSeconds = breakDuration * 60
            remainingSeconds = totalSeconds
            showBreakBanner = true
            startTimer()
        } else if phase == .breakTime {
            phase = .idle
            activeLaunchRequest = nil
            linkedTaskTitle = nil
            linkedEnergyContext = nil
            resetToFocusDuration()
            showFocusBanner = true
        }
    }
}
