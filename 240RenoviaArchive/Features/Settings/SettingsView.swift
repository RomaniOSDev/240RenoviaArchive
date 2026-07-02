import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var storage: AppStorage
    @State private var showResetAlert = false
    @State private var showExport = false
    @State private var exportItems: [Any] = []

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackgroundView()

                ScrollView {
                    VStack(spacing: 20) {
                        statsCard
                        settingsGroup
                        Text("Version \(appVersion)")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                            .frame(maxWidth: .infinity)
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 100)
                }
                .clearScrollBackground()
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .alert("Reset All Data?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) { FeedbackService.lightTap() }
                Button("Reset", role: .destructive) {
                    FeedbackService.warning()
                    storage.resetAllData()
                }
            } message: {
                Text("This will permanently delete all tasks, habits, focus history, and achievements.")
            }
            .sheet(isPresented: $showExport) {
                ShareSheet(items: exportItems)
            }
        }
        .background(Color.clear)
    }

    private var statsCard: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(alignment: .leading, spacing: 14) {
                SectionTitle(title: "Your Stats")
                HStack(spacing: 10) {
                    StatTile(value: "\(storage.tasks.count + storage.habits.count)", label: "Entries", icon: "tray.full")
                    StatTile(value: "\(storage.totalMinutesUsed)", label: "Minutes", icon: "clock")
                    StatTile(value: "\(storage.streakDays)", label: "Streak", icon: "flame.fill")
                }
            }
        }
    }

    private var settingsGroup: some View {
        VStack(spacing: 0) {
            SettingsCell(title: "Export Daily Plan", icon: "square.and.arrow.up") {
                let text = ExportService.dailyPlanText(storage: storage)
                exportItems = ExportService.pdfData(from: text, title: "Daily Plan").map { [$0] } ?? [text]
                showExport = true
            }
            divider
            SettingsCell(title: "Export Weekly Review", icon: "doc.richtext") {
                if let snapshot = storage.weeklySnapshots.first {
                    let text = ExportService.weeklySnapshotText(snapshot)
                    exportItems = ExportService.pdfData(from: text, title: "Weekly Review").map { [$0] } ?? [text]
                    showExport = true
                }
            }
            divider
            SettingsCell(title: "Rate Us", icon: "star.fill") {
                FeedbackService.lightTap()
                rateApp()
            }
            divider
            SettingsCell(title: "Privacy Policy", icon: "hand.raised.fill") {
                FeedbackService.lightTap()
                openPrivacyPolicy()
            }
            divider
            SettingsCell(title: "Terms of Service", icon: "doc.text.fill") {
                FeedbackService.lightTap()
                openTermsOfService()
            }
            divider
            SettingsCell(title: "Reset All Data", icon: "trash.fill", destructive: true) {
                showResetAlert = true
            }
        }
        .depthSurface(cornerRadius: 18, elevation: .card)
    }

    private var divider: some View {
        Divider().background(Color("AppTextSecondary").opacity(0.15)).padding(.leading, 68)
    }

    private func openPrivacyPolicy() {
        if let url = AppLinks.privacyPolicy.url {
            UIApplication.shared.open(url)
        }
    }

    private func openTermsOfService() {
        if let url = AppLinks.termsOfService.url {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
