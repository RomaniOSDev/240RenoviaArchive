import SwiftUI

struct CarryOverView: View {
    @EnvironmentObject private var storage: AppStorage

    var body: some View {
        ZStack {
            AppBackgroundView()

            ScrollView {
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(Color("AppAccent").opacity(0.15))
                            .frame(width: 96, height: 96)
                        Image(systemName: "arrow.uturn.forward.circle.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(Color("AppAccent"))
                    }

                    VStack(spacing: 10) {
                        Text("Yesterday's Open Tasks")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Color("AppTextPrimary"))
                            .multilineTextAlignment(.center)
                        Text("You have \(storage.carryOverCandidates.count) unfinished task(s). Move, complete, or snooze each one.")
                            .font(.subheadline)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .multilineTextAlignment(.center)
                    }

                    ForEach(storage.carryOverCandidates) { task in
                        CarryOverTaskCell(
                            task: task,
                            onMove: {
                                storage.carryOverTask(task.id)
                                FeedbackService.success()
                            },
                            onComplete: {
                                storage.completeTask(task.id)
                                FeedbackService.success()
                            },
                            onSnooze: {
                                storage.snoozeTask(task.id)
                            }
                        )
                    }

                    PrimaryButton(title: "Continue to Today", icon: "sun.max.fill") {
                        storage.finishCarryOverFlow()
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 32)
            }
            .clearScrollBackground()
        }
    }
}
