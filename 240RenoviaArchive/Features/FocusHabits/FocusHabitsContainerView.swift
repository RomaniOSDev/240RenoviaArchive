import SwiftUI

struct FocusHabitsContainerView: View {
    @State private var selectedFeature = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                segmentButton("Focus", icon: "timer", tag: 0)
                segmentButton("Habits", icon: "calendar.circle", tag: 1)
            }
            .padding(6)
            .depthSurface(cornerRadius: 16, elevation: .low)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 6)

            if selectedFeature == 0 {
                FocusSessionView()
            } else {
                HabitsView()
            }
        }
        .background(Color.clear)
    }

    private func segmentButton(_ title: String, icon: String, tag: Int) -> some View {
        Button {
            FeedbackService.lightTap()
            withAnimation(.easeInOut(duration: 0.25)) {
                selectedFeature = tag
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(selectedFeature == tag ? Color("AppTextPrimary") : Color("AppTextSecondary"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(selectedFeature == tag ? DepthStyle.primaryGradient() : LinearGradient(colors: [.clear], startPoint: .top, endPoint: .bottom))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
