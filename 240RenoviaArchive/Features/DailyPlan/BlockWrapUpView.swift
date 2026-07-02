import SwiftUI

struct BlockWrapUpView: View {
    @EnvironmentObject private var storage: AppStorage
    @Environment(\.dismiss) private var dismiss

    let block: TimeBlock

    @State private var selectedCompleted: Set<String> = []
    @State private var selectedCarry: Set<String> = []

    private var blockTasks: [TaskItem] {
        storage.tasks(in: block).filter { !$0.completed }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color("AppBackground").ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        AppCard(accent: Color("AppPrimary")) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Block Wrap-Up")
                                    .font(.title3.weight(.bold))
                                    .foregroundStyle(Color("AppTextPrimary"))
                                Text("\(block.timeRangeLabel) — \(block.label)")
                                    .font(.subheadline)
                                    .foregroundStyle(Color("AppTextSecondary"))
                                EnergyBadge(context: block.energyContext)
                            }
                        }

                        if blockTasks.isEmpty {
                            EmptyStateView(
                                systemImage: "checkmark.seal.fill",
                                title: "Block Complete!",
                                message: "All tasks in this block are done."
                            )
                        } else {
                            SectionTitle(title: "What did you finish?")
                            ForEach(blockTasks) { task in
                                wrapUpRow(task: task, selection: $selectedCompleted, tint: Color("AppPrimary"))
                            }

                            SectionTitle(title: "Carry to next block?", subtitle: "Select remaining tasks to move")
                                .padding(.top, 8)

                            ForEach(blockTasks.filter { !selectedCompleted.contains($0.id) }) { task in
                                wrapUpRow(task: task, selection: $selectedCarry, tint: Color("AppAccent"))
                            }
                        }

                        PrimaryButton(title: "Save Wrap-Up", icon: "checkmark") {
                            FeedbackService.mediumTap()
                            storage.completeBlockWrapUp(
                                blockId: block.id,
                                completedTaskIds: Array(selectedCompleted),
                                carryTaskIds: Array(selectedCarry)
                            )
                            FeedbackService.success()
                            dismiss()
                        }
                    }
                    .padding(20)
                }
                .clearScrollBackground()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .onAppear {
            selectedCompleted = []
            selectedCarry = Set(blockTasks.map(\.id))
        }
    }

    private func wrapUpRow(task: TaskItem, selection: Binding<Set<String>>, tint: Color) -> some View {
        let isOn = selection.wrappedValue.contains(task.id)
        return Button {
            FeedbackService.lightTap()
            if isOn {
                selection.wrappedValue.remove(task.id)
            } else {
                selection.wrappedValue.insert(task.id)
            }
        } label: {
            HStack(spacing: 12) {
                IconCircle(
                    systemImage: isOn ? "checkmark" : "circle",
                    size: 36,
                    iconSize: .caption,
                    fill: tint
                )
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(2)
                    EnergyBadge(context: task.energyContext, compact: true)
                }
                Spacer()
            }
            .padding(12)
            .depthSurface(cornerRadius: 14, elevation: .low)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isOn ? tint.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
