import SwiftUI

struct FocusSessionView: View {
    @EnvironmentObject private var storage: AppStorage
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = FocusSessionViewModel()

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(spacing: 24) {
                    if let title = viewModel.linkedTaskTitle {
                        InsightBanner(icon: "target", message: "Focusing on: \(title)", tint: Color("AppPrimary"))
                    }

                    if !viewModel.hasHistory && viewModel.phase == .idle {
                        ClockIllustration()
                            .frame(height: 120)
                            .padding(.top, 8)

                        Text("Start your first focus session")
                            .font(.subheadline)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }

                    progressRing
                        .opacity(viewModel.fadeOutProgress ? 0.5 : 1)
                        .animation(.easeOut(duration: 0.6), value: viewModel.fadeOutProgress)

                    controlButtons

                    durationSliders

                    if viewModel.hasHistory {
                        sessionHistoryList
                        categoryStatsCard
                        sessionChart
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 100)
            }
            .clearScrollBackground()

            if viewModel.showBreakBanner {
                transitionBanner("Break time! Take a short rest.")
            }

            if viewModel.showFocusBanner {
                transitionBanner("Break over. Ready for another focus session?")
            }

            SuccessCheckmarkOverlay(isVisible: $viewModel.showSuccessCheckmark)
        }
        .navigationTitle("Focus Session")
        .navigationBarTitleDisplayMode(.large)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Color("AppBackground"), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear { viewModel.bind(storage: storage) }
        .onReceive(NotificationCenter.default.publisher(for: .focusLaunchRequested)) { _ in
            viewModel.applyPendingLaunchIfNeeded()
        }
        .onChange(of: scenePhase) { phase in
            viewModel.setSceneActive(phase == .active)
        }
        .onChange(of: viewModel.showBreakBanner) { show in
            if show {
                dismissBanner($viewModel.showBreakBanner)
            }
        }
        .onChange(of: viewModel.showFocusBanner) { show in
            if show {
                dismissBanner($viewModel.showFocusBanner)
            }
        }
    }

    private var progressRing: some View {
        ZStack {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("AppAccent").opacity(0.22), Color.clear],
                            center: .center,
                            startRadius: 70,
                            endRadius: 125
                        )
                    )
                    .frame(width: 248, height: 248)
                Circle()
                    .fill(Color("AppSurface").opacity(0.35))
                    .frame(width: 248, height: 248)
                Circle()
                    .stroke(Color("AppSurface"), lineWidth: 18)
                    .frame(width: 230, height: 230)
            }
            .compositingGroup()
            .depthShadow(.card)

            Circle()
                .trim(from: 0, to: viewModel.phase == .idle ? 0 : viewModel.progress)
                .stroke(
                    AngularGradient(
                        colors: [Color("AppPrimary"), Color("AppAccent"), Color("AppPrimary")],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .frame(width: 230, height: 230)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: viewModel.progress)

            VStack(spacing: 8) {
                Text(viewModel.formattedTime(viewModel.remainingSeconds))
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .monospacedDigit()
                Text(phaseLabel.uppercased())
                    .font(.caption.weight(.heavy))
                    .foregroundStyle(Color("AppAccent"))
                    .tracking(1.2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    private var phaseLabel: String {
        switch viewModel.phase {
        case .idle: return "Ready"
        case .focus: return "Focusing"
        case .breakTime: return "Break"
        case .paused: return "Paused"
        }
    }

    private var controlButtons: some View {
        VStack(spacing: 12) {
            if viewModel.phase == .idle {
                PrimaryButton(title: "Begin Focus", icon: "play.fill") {
                    viewModel.beginFocus()
                }
            } else {
                HStack(spacing: 12) {
                    SecondaryButton(
                        title: viewModel.phase == .paused ? "Resume" : "Pause",
                        icon: viewModel.phase == .paused ? "play.fill" : "pause.fill"
                    ) {
                        if viewModel.phase == .paused {
                            viewModel.resumeFromPaused()
                        } else {
                            viewModel.pause()
                        }
                    }
                    SecondaryButton(title: "Reset", icon: "arrow.counterclockwise") {
                        viewModel.reset()
                    }
                }
            }
        }
    }

    private var durationSliders: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Session: \(viewModel.sessionDuration) min")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Slider(
                        value: Binding(
                            get: { Double(viewModel.sessionDuration) },
                            set: { viewModel.updateSessionDuration($0) }
                        ),
                        in: 5...60,
                        step: 5
                    )
                    .tint(Color("AppAccent"))
                    .disabled(viewModel.phase != .idle)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Break: \(viewModel.breakDuration) min")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Slider(
                        value: Binding(
                            get: { Double(viewModel.breakDuration) },
                            set: { viewModel.updateBreakDuration($0) }
                        ),
                        in: 1...30,
                        step: 1
                    )
                    .tint(Color("AppAccent"))
                    .disabled(viewModel.phase != .idle)
                }
            }
        }
    }

    private var sessionHistoryList: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 12) {
                SectionTitle(title: "Session History")
                ForEach(viewModel.recentSessions.prefix(5)) { session in
                    FocusSessionCell(session: session)
                }
            }
        }
    }

    private var categoryStatsCard: some View {
        Group {
            if !viewModel.categoryStats.isEmpty {
                AppCard(accent: Color("AppAccent")) {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionTitle(title: "Focus by Category")
                        ForEach(viewModel.categoryStats, id: \.category.id) { item in
                            HStack {
                                CategoryChip(title: item.category.displayName)
                                Spacer()
                                Text("\(item.minutes) min")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(Color("AppAccent"))
                            }
                        }
                    }
                }
            }
        }
    }

    private var sessionChart: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Recent Sessions")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(Color("AppTextPrimary"))

                HStack(alignment: .bottom, spacing: 12) {
                    ForEach(viewModel.recentSessions.reversed()) { session in
                        VStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [Color("AppPrimary"), Color("AppAccent")],
                                        startPoint: .bottom,
                                        endPoint: .top
                                    )
                                )
                                .frame(width: 28, height: max(12, CGFloat(session.durationMinutes) * 2.2))
                            Text(shortDay(session.date))
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(Color("AppTextSecondary"))
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 140, alignment: .bottom)
            }
        }
    }

    private func shortDay(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }

    private func transitionBanner(_ text: String) -> some View {
        VStack {
            Text(text)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("AppTextPrimary"))
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(DepthStyle.primaryGradient())
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color("AppTextPrimary").opacity(0.15), lineWidth: 1)
                )
                .depthShadow(.raised)
                .padding(.top, 8)
            Spacer()
        }
        .transition(.move(edge: .top).combined(with: .opacity))
        .animation(.easeInOut(duration: 0.3), value: viewModel.showBreakBanner)
    }

    private func dismissBanner(_ binding: Binding<Bool>) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation(.easeInOut(duration: 0.3)) {
                binding.wrappedValue = false
            }
        }
    }
}

private struct ClockIllustration: View {
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color("AppSurface"), lineWidth: 8)
                .frame(width: 100, height: 100)

            Circle()
                .trim(from: 0, to: 0.25)
                .stroke(Color("AppAccent"), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: 100, height: 100)
                .rotationEffect(.degrees(-90))

            Image(systemName: "clock.fill")
                .font(.title)
                .foregroundStyle(Color("AppAccent"))
        }
    }
}
