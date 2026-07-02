import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var storage: AppStorage
    @State private var selectedTab: AppTab = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .home:
                    HomeView()
                case .plan:
                    DailyPlanView()
                case .focusHabits:
                    NavigationStack {
                        FocusHabitsContainerView()
                    }
                    .transparentScreenChrome()
                case .review:
                    WeeklyReviewView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            customTabBar

            if let achievement = storage.newlyUnlockedAchievement {
                VStack {
                    AchievementBannerView(achievement: achievement) {
                        storage.dismissAchievementBanner()
                    }
                    Spacer()
                }
                .padding(.top, 8)
                .zIndex(10)
            }
        }
        .background(Color.clear)
        .onChange(of: storage.requestedTab) { route in
            guard let route else { return }
            selectedTab = AppTab(route: route)
            storage.requestedTab = nil
        }
        .onReceive(NotificationCenter.default.publisher(for: .focusLaunchRequested)) { _ in
            selectedTab = .focusHabits
        }
    }

    private var customTabBar: some View {
        HStack(spacing: 4) {
            ForEach(AppTab.allCases, id: \.rawValue) { tab in
                CustomTabItem(tab: tab, isSelected: selectedTab == tab) {
                    FeedbackService.lightTap()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .background(DepthStyle.surfaceGradient())
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .depthBorder(cornerRadius: 24)
        .compositingGroup()
        .depthShadow(.floating)
        .padding(.horizontal, 12)
        .padding(.bottom, 8)
    }
}

private struct CustomTabItem: View {
    let tab: AppTab
    let isSelected: Bool
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(DepthStyle.primaryGradient())
                            .frame(width: 46, height: 30)
                    }
                    Image(systemName: tab.icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(isSelected ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                }
                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .bold : .medium))
                    .foregroundStyle(isSelected ? Color("AppTextPrimary") : Color("AppTextSecondary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            .frame(maxWidth: .infinity)
            .scaleEffect(isPressed ? 0.92 : 1)
        }
        .buttonStyle(.plain)
        .frame(minHeight: 50)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

enum AppTab: Int, CaseIterable {
    case home
    case plan
    case focusHabits
    case review
    case settings

    var title: String {
        switch self {
        case .home: return "Home"
        case .plan: return "Plan"
        case .focusHabits: return "Focus"
        case .review: return "Review"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .plan: return "calendar.day.timeline.left"
        case .focusHabits: return "timer"
        case .review: return "chart.bar.doc.horizontal"
        case .settings: return "gearshape.fill"
        }
    }

    var route: AppTabRoute {
        switch self {
        case .home: return .home
        case .plan: return .plan
        case .focusHabits: return .focusHabits
        case .review: return .review
        case .settings: return .settings
        }
    }

    init(route: AppTabRoute) {
        switch route {
        case .home: self = .home
        case .plan: self = .plan
        case .focusHabits: self = .focusHabits
        case .review: self = .review
        case .settings: self = .settings
        }
    }
}
