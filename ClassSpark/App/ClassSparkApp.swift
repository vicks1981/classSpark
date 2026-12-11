import SwiftUI
import SwiftData

@main
struct ClassSparkApp: App {
    private static var isRunningUnitTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    init() {
        guard !Self.isRunningUnitTests else { return }
        // Register UNUserNotificationCenter delegate immediately on cold/background launches.
        _ = NotificationManager.shared
    }

    var body: some Scene {
        WindowGroup {
            if Self.isRunningUnitTests {
                Color.clear
            } else {
                RootAppView()
                    .modelContainer(SharedDatabase.container)
            }
        }
    }
}

private struct RootAppView: View {
    @StateObject private var notifier = NotificationManager.shared

    var body: some View {
        Group {
            if notifier.hasCompletedOnboarding {
                DashboardView()
            } else {
                OnboardingView(notifier: notifier)
            }
        }
        .environmentObject(notifier)
        .onOpenURL { url in
            notifier.handleIncomingURL(url)
        }
        .sheet(item: $notifier.pendingImportPack) { pack in
            SparkPackImportSheet(pack: pack)
                .environmentObject(notifier)
        }
        .alert(
            "Couldn't Import Spark Pack",
            isPresented: Binding(
                get: { notifier.importErrorMessage != nil },
                set: { if !$0 { notifier.importErrorMessage = nil } }
            )
        ) {
            Button("OK", role: .cancel) {
                notifier.importErrorMessage = nil
            }
        } message: {
            Text(notifier.importErrorMessage ?? "")
        }
    }
}
