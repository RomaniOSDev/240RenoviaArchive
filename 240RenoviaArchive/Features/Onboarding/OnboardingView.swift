import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var storage: AppStorage
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            imageName: "OnboardingPlan",
            badge: "Daily Plan",
            badgeIcon: "calendar.day.timeline.left",
            headline: "Plan Your Day",
            description: "Structure your work into time blocks and match tasks to your energy level.",
            highlights: ["Time blocks", "Energy tags", "Smart carry-over"]
        ),
        OnboardingPage(
            imageName: "OnboardingTasks",
            badge: "Task Planner",
            badgeIcon: "checklist",
            headline: "Track Tasks Easily",
            description: "Capture priorities, categories, and context — then focus on what matters.",
            highlights: ["Priorities", "Categories", "Quick capture"]
        ),
        OnboardingPage(
            imageName: "OnboardingFocus",
            badge: "Focus & Habits",
            badgeIcon: "timer",
            headline: "Build Lasting Habits",
            description: "Run focus sessions, review your week, and grow your streak day by day.",
            highlights: ["Pomodoro timer", "Habit streaks", "Weekly review"]
        )
    ]

    var body: some View {
        ZStack {
            AppBackgroundView()

            VStack(spacing: 0) {
                headerBar

                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        onboardingPage(page, index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentPage)

                pageIndicators
                    .padding(.bottom, 20)

                PrimaryButton(
                    title: currentPage < pages.count - 1 ? "Continue" : "Get Started",
                    icon: currentPage < pages.count - 1 ? "arrow.right" : "checkmark"
                ) {
                    advance()
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 36)
            }
        }
    }

    private var headerBar: some View {
        HStack {
            Spacer()
            if currentPage < pages.count - 1 {
                Button("Skip") {
                    FeedbackService.lightTap()
                    finishOnboarding()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))
                .padding(.horizontal, 24)
                .padding(.top, 12)
                .padding(.bottom, 4)
            }
        }
        .frame(height: currentPage < pages.count - 1 ? 44 : 16)
    }

    private var pageIndicators: some View {
        HStack(spacing: 8) {
            ForEach(0..<pages.count, id: \.self) { index in
                Capsule()
                    .fill(
                        index == currentPage
                            ? AnyShapeStyle(DepthStyle.primaryGradient())
                            : AnyShapeStyle(Color("AppTextSecondary").opacity(0.35))
                    )
                    .frame(width: index == currentPage ? 28 : 8, height: 8)
                    .animation(.spring(response: 0.35, dampingFraction: 0.75), value: currentPage)
            }
        }
    }

    @ViewBuilder
    private func onboardingPage(_ page: OnboardingPage, index: Int) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                OnboardingHeroImage(
                    imageName: page.imageName,
                    badge: page.badge,
                    badgeIcon: page.badgeIcon
                )
                .modifier(OnboardingAppearModifier(isActive: currentPage == index))
                .padding(.horizontal, 24)
                .padding(.top, 8)

                AppCard(accent: Color("AppPrimary")) {
                    VStack(spacing: 14) {
                        Text(page.headline)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)

                        Text(page.description)
                            .font(.body)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)

                        highlightChips(page.highlights)
                    }
                }
                .padding(.horizontal, 24)
                .modifier(OnboardingTextAppearModifier(isActive: currentPage == index))
            }
            .padding(.bottom, 12)
        }
    }

    private func highlightChips(_ items: [String]) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
            ForEach(items, id: \.self) { item in
                Text(item)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color("AppAccent"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .background(DepthStyle.accentSoftGradient())
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color("AppAccent").opacity(0.25), lineWidth: 1))
            }
        }
    }

    private func advance() {
        if currentPage < pages.count - 1 {
            FeedbackService.lightTap()
            withAnimation(.easeInOut(duration: 0.3)) {
                currentPage += 1
            }
        } else {
            finishOnboarding()
        }
    }

    private func finishOnboarding() {
        FeedbackService.mediumTap()
        storage.hasSeenOnboarding = true
    }
}

// MARK: - Models

private struct OnboardingPage {
    let imageName: String
    let badge: String
    let badgeIcon: String
    let headline: String
    let description: String
    let highlights: [String]
}

// MARK: - Hero image card

private struct OnboardingHeroImage: View {
    let imageName: String
    let badge: String
    let badgeIcon: String

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 240)
                .clipped()

            LinearGradient(
                colors: [Color.clear, Color("AppBackground").opacity(0.9)],
                startPoint: .center,
                endPoint: .bottom
            )

            Label(badge, systemImage: badgeIcon)
                .font(.caption.weight(.bold))
                .foregroundStyle(Color("AppAccent"))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Color("AppBackground").opacity(0.65))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color("AppAccent").opacity(0.3), lineWidth: 1))
                .padding(16)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 240)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .depthBorder(cornerRadius: 22)
        .compositingGroup()
        .depthShadow(.raised)
    }
}

// MARK: - Animations

private struct OnboardingAppearModifier: ViewModifier {
    let isActive: Bool
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(appeared && isActive ? 1 : 0.92)
            .opacity(appeared && isActive ? 1 : 0.35)
            .offset(y: appeared && isActive ? 0 : 18)
            .onAppear { animateIn() }
            .onChange(of: isActive) { active in
                if active { animateIn() }
            }
    }

    private func animateIn() {
        appeared = false
        withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
            appeared = true
        }
    }
}

private struct OnboardingTextAppearModifier: ViewModifier {
    let isActive: Bool
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .opacity(appeared && isActive ? 1 : 0)
            .offset(y: appeared && isActive ? 0 : 12)
            .onAppear { animateIn() }
            .onChange(of: isActive) { active in
                if active { animateIn() }
            }
    }

    private func animateIn() {
        appeared = false
        withAnimation(.easeOut(duration: 0.35).delay(0.08)) {
            appeared = true
        }
    }
}
