import SwiftUI
import SwiftData

@main
struct ClassSparkApp: App {
    private static var isRunningUnitTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }

    init() {
        guard !Self.isRunningUnitTests else { return }
        // Register UNUserNotificationCenter delegate and StoreKit 2 listener immediately on launch.
        _ = NotificationManager.shared
        _ = PackStoreManager.shared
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
    @StateObject private var store = PackStoreManager.shared

    var body: some View {
        Group {
            if notifier.hasCompletedOnboarding {
                DashboardView()
            } else {
                OnboardingView(notifier: notifier)
            }
        }
        .environmentObject(notifier)
        .environmentObject(store)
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
