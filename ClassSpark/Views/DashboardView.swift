import SwiftUI
import SwiftData
import Charts
import UIKit

struct DashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var notifier: NotificationManager
    @EnvironmentObject private var store: PackStoreManager
    @Query(sort: \ActivityLog.timestamp, order: .reverse) private var allLogs: [ActivityLog]

    @State private var chartMode: ChartDisplayMode = .byCategory
    @State private var filterCategory: ActivityCategory? = nil
    @State private var showingQuickLogSheet = false
    @State private var quickLogCategory: ActivityCategory? = nil
    @State private var showingSettingsSheet = false
    @State private var showingLibrarySheet = false
    @State private var showingStoreSheet = false
    @State private var lastLoggedUndoEntry: (logID: UUID, activity: ClassroomActivity, restoreToCard: Bool)?
    @State private var undoDismissTask: Task<Void, Never>?

    private let summaryColumns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    private var filteredLogs: [ActivityLog] {
        _ = notifier.lastLoggedChangeToken
        return StreakCalculator.filterLogs(allLogs, timeframe: notifier.selectedTab)
    }

    private var todaysCount: Int {
        _ = notifier.lastLoggedChangeToken
        return StreakCalculator.filterLogs(allLogs, timeframe: .today).count
    }

    private var timeframeMinutes: Int {
        filteredLogs.reduce(0) { $0 + $1.durationMinutes }
    }

    private var activeDayStreak: Int {
        _ = notifier.lastLoggedChangeToken
        return StreakCalculator.activeDayStreak(
            timestamps: allLogs.map(\.timestamp),
            activeWeekdays: notifier.activeWeekdays
        )
    }

    private func count(for category: ActivityCategory) -> Int {
        filteredLogs.filter { $0.category == category }.count
    }

    private var dailyTrendPoints: [DailyTrendPoint] {
        let dayCount = (notifier.selectedTab == .month) ? 14 : 7
        return StreakCalculator.dailyTrendPoints(logs: filteredLogs, dayCount: dayCount)
    }

    private var csvExportDocument: String {
        StreakCalculator.generateCSV(logs: allLogs)
    }

    private func logActivity(_ activity: ClassroomActivity, rollNext: Bool = false) {
        let wasBelowGoal = todaysCount < notifier.dailyGoalActivities
        let log = ActivityLog(
            activityTitle: activity.title,
            categoryKey: activity.category.rawValue,
            durationMinutes: activity.durationMinutes
        )
        modelContext.insert(log)
        try? modelContext.save()
        notifier.lastLoggedChangeToken = UUID()
        notifier.updateAfternoonSummaryNotification()

        let nowAtOrAboveGoal = (todaysCount + 1) >= notifier.dailyGoalActivities
        if wasBelowGoal && nowAtOrAboveGoal {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }

        if rollNext {
            withAnimation(.spring(duration: 0.3)) {
                notifier.rollCurrentSpark(preferredCategory: filterCategory)
            }
        }

        // Show 4.5-second Undo toast so accidental Done! taps in class are effortless to reverse
        undoDismissTask?.cancel()
        withAnimation(.spring(duration: 0.28)) {
            lastLoggedUndoEntry = (logID: log.id, activity: activity, restoreToCard: rollNext)
        }
        undoDismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 4_500_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) {
                lastLoggedUndoEntry = nil
            }
        }
    }

    private func undoLastLoggedSpark() {
        guard let entry = lastLoggedUndoEntry else { return }
        undoDismissTask?.cancel()
        if let target = allLogs.first(where: { $0.id == entry.logID }) {
            modelContext.delete(target)
            try? modelContext.save()
            notifier.lastLoggedChangeToken = UUID()
            notifier.updateAfternoonSummaryNotification()
        }
        if entry.restoreToCard {
            withAnimation(.easeInOut(duration: 0.2)) {
                notifier.currentSpark = entry.activity
            }
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        withAnimation(.easeOut(duration: 0.2)) {
            lastLoggedUndoEntry = nil
        }
    }

    var body: some View {
        NavigationStack {
            List {
                // Notification Permission Warning Banner (if denied in iOS Settings)
                if notifier.authorizationChecked && !notifier.isAuthorized {
                    Section {
                        VStack(alignment: .leading, spacing: 10) {
                            Label("Notifications Are Disabled", systemImage: "bell.slash.fill")
                                .font(.headline)
                                .foregroundStyle(.red)
                            Text("Enable notifications in iOS Settings so ClassSpark can send hourly classroom prompts to your iPhone and Apple Watch.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Button {
                                if let url = URL(string: UIApplication.openSettingsURLString) {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                Text("Open iOS Settings")
                                    .font(.subheadline.bold())
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                // Timeframe Picker + Daily Class Goal / School-Day Streak Card
                Section {
                    VStack(spacing: 12) {
                        Picker("Timeframe", selection: $notifier.selectedTab) {
                            ForEach(Timeframe.allCases) { frame in
                                Text(frame.rawValue).tag(frame)
                            }
                        }
                        .pickerStyle(.segmented)

                        VStack(spacing: 8) {
                            HStack {
                                Label(
                                    "Today's Class Goal: \(todaysCount) / \(notifier.dailyGoalActivities)",
                                    systemImage: todaysCount >= notifier.dailyGoalActivities ? "star.circle.fill" : "sparkles"
                                )
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(todaysCount >= notifier.dailyGoalActivities ? .green : .primary)

                                Spacer()

                                HStack(spacing: 4) {
                                    Image(systemName: "flame.fill")
                                        .foregroundStyle(activeDayStreak > 0 ? .orange : .secondary)
                                    Text("\(activeDayStreak)d streak")
                                        .font(.caption.bold())
                                        .foregroundStyle(activeDayStreak > 0 ? .orange : .secondary)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.orange.opacity(activeDayStreak > 0 ? 0.14 : 0.06))
                                .clipShape(Capsule())
                            }

                            ProgressView(
                                value: min(Double(todaysCount), Double(notifier.dailyGoalActivities)),
                                total: Double(max(1, notifier.dailyGoalActivities))
                            )
                            .tint(todaysCount >= notifier.dailyGoalActivities ? .green : .teal)
                        }
                        .padding(12)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                // Live Teacher Prompt Card (Read-Aloud Instructions + Timer + Roll Again + Done)
                Section("Ready to Call Out") {
                    VStack(spacing: 10) {
                        SparkCardView(
                            activity: notifier.currentSpark,
                            filterCategory: $filterCategory,
                            onComplete: { activity in
                                logActivity(activity, rollNext: true)
                            },
                            onRollAgain: { preferred in
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    notifier.rollCurrentSpark(preferredCategory: preferred)
                                }
                            }
                        )

                        // Compact Next Scheduled / Paused status pill right under the main card
                        if notifier.pauseRestOfToday {
                            HStack(spacing: 8) {
                                Label("Paused for Rest of Today", systemImage: "moon.zzz.fill")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.orange)
                                Spacer()
                                Button("Resume") {
                                    notifier.setPauseRestOfToday(false)
                                }
                                .font(.caption.bold())
                                .buttonStyle(.bordered)
                                .tint(.orange)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.orange.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        } else if let next = notifier.nextScheduledPrompt {
                            HStack(spacing: 8) {
                                Image(systemName: "clock.badge.checkmark")
                                    .font(.caption)
                                    .foregroundStyle(.teal)
                                Text("Next alert: \(next.activityTitle)")
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1)
                                Spacer()
                                Text(next.fireDate.formatted(date: .omitted, time: .shortened))
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                // Category Summary Grid (3 Categories + Highlighted Total Card)
                Section("\(notifier.selectedTab.rawValue) Mix") {
                    LazyVGrid(columns: summaryColumns, spacing: 10) {
                        ForEach(ActivityCategory.allCases) { category in
                            let catCount = count(for: category)
                            Button {
                                quickLogCategory = category
                                showingQuickLogSheet = true
                            } label: {
                                VStack(spacing: 5) {
                                    HStack(spacing: 5) {
                                        Image(systemName: category.iconName)
                                            .font(.caption)
                                            .foregroundStyle(category.color)
                                        Text("\(catCount)")
                                            .font(.title2.bold())
                                            .foregroundStyle(category.color)
                                            .monospacedDigit()
                                    }
                                    Text(category.displayName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .multilineTextAlignment(.center)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .padding(.horizontal, 8)
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }

                        VStack(spacing: 5) {
                            Text("\(filteredLogs.count)")
                                .font(.title2.bold())
                                .foregroundStyle(.primary)
                                .monospacedDigit()
                            Text("Total (\(timeframeMinutes) min)")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.teal)
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 8)
                        .background(Color.teal.opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Color.teal.opacity(0.35), lineWidth: 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }

                // Visual Chart (By Category + Daily Trend)
                Section {
                    if notifier.selectedTab != .today {
                        Picker("Chart View", selection: $chartMode) {
                            ForEach(ChartDisplayMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.vertical, 4)
                    }

                    if notifier.selectedTab == .today || chartMode == .byCategory {
                        Chart {
                            ForEach(ActivityCategory.allCases) { category in
                                let catCount = count(for: category)
                                BarMark(
                                    x: .value("Category", category.shortName),
                                    y: .value("Sparks", catCount)
                                )
                                .foregroundStyle(category.color.gradient)
                                .cornerRadius(6)
                                .annotation(position: .top) {
                                    Text("\(catCount)")
                                        .font(.caption2.bold())
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                            }
                        }
                        .frame(height: 185)
                        .padding(.vertical, 8)
                    } else {
                        Chart {
                            ForEach(dailyTrendPoints) { item in
                                BarMark(
                                    x: .value("Day", item.date, unit: .day),
                                    y: .value("Sparks", item.count)
                                )
                                .foregroundStyle(Color.teal.gradient)
                                .cornerRadius(4)
                            }
                            RuleMark(y: .value("Daily Goal", notifier.dailyGoalActivities))
                                .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                                .foregroundStyle(.green)
                                .annotation(position: .top, alignment: .trailing) {
                                    Text("Goal \(notifier.dailyGoalActivities)")
                                        .font(.caption2.bold())
                                        .foregroundStyle(.green)
                                }
                        }
                        .frame(height: 185)
                        .padding(.vertical, 8)
                    }
                } header: {
                    Text("Class Activity Chart")
                } footer: {
                    Text("Tap any category card above to pick and log a specific classroom activity.")
                }

                // Notification Categories & Library
                Section {
                    ForEach(ActivityCategory.allCases) { category in
                        let isSelected = notifier.isCategoryEnabled(category)
                        let isLastSelected = isSelected && notifier.enabledCategories.count == 1
                        let activeInCategory = notifier.activeActivities.filter { $0.category == category }.count

                        Button {
                            notifier.toggleCategory(category)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                                    .font(.title3)
                                    .foregroundStyle(isSelected ? category.color : .secondary)

                                Image(systemName: category.iconName)
                                    .font(.subheadline)
                                    .foregroundStyle(category.color)
                                    .frame(width: 22)

                                Text(category.displayName)
                                    .foregroundStyle(.primary)

                                Spacer()

                                Text("\(activeInCategory) sparks")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(isLastSelected)
                        .opacity(isLastSelected ? 0.6 : 1.0)
                    }

                    Button {
                        showingStoreSheet = true
                    } label: {
                        HStack {
                            Label("Spark Pack Store", systemImage: "bag.badge.plus")
                                .foregroundStyle(.teal)
                            Spacer()
                            Text("\(store.unlockedStorePacks.count)/\(StorePackCatalog.allPacks.count) unlocked")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Button {
                        showingLibrarySheet = true
                    } label: {
                        HStack {
                            Label("Browse & Add Custom Sparks", systemImage: "books.vertical.fill")
                            Spacer()
                            Text("\(notifier.activeActivities.count) active")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Prompt Categories · \(notifier.selectedAgeBandsLabel)")
                } footer: {
                    Text("Choose which categories appear in hourly school-day notifications (at least one required).")
                }

                // Upcoming Schedule Status & Quick Actions
                Section("School Schedule & Controls") {
                    if notifier.pauseRestOfToday {
                        HStack {
                            Label("Paused for Rest of Today", systemImage: "moon.zzz.fill")
                                .foregroundStyle(.orange)
                            Spacer()
                            Button("Resume") {
                                notifier.setPauseRestOfToday(false)
                            }
                            .font(.subheadline.bold())
                        }
                    } else if let next = notifier.nextScheduledPrompt {
                        HStack {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Next: \(next.activityTitle)")
                                        .font(.subheadline.weight(.semibold))
                                    Text(
                                        next.fireDate.formatted(date: .omitted, time: .shortened)
                                        + " (\(StreakCalculator.formatHourShort(notifier.startHour))–\(StreakCalculator.formatHourShort(notifier.endHour)))"
                                    )
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                }
                            } icon: {
                                Image(systemName: "clock.badge.checkmark")
                                    .foregroundStyle(.teal)
                            }
                            Spacer()
                            Text("\(notifier.pendingPromptCount) queued")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(.tertiarySystemFill))
                                .clipShape(Capsule())
                        }
                    }

                    Button {
                        quickLogCategory = nil
                        showingQuickLogSheet = true
                    } label: {
                        Label("Pick & Log an Activity…", systemImage: "plus.circle.fill")
                    }

                    Button {
                        showingSettingsSheet = true
                    } label: {
                        Label(
                            "School Schedule & Settings (\(StreakCalculator.formatHourShort(notifier.startHour))–\(StreakCalculator.formatHourShort(notifier.endHour)))",
                            systemImage: "slider.horizontal.3"
                        )
                    }

                    if !allLogs.isEmpty {
                        ShareLink(
                            item: csvExportDocument,
                            subject: Text("ClassSpark Activity History"),
                            message: Text("Exported \(allLogs.count) classroom sparks from ClassSpark.")
                        ) {
                            Label("Export Class History (CSV)", systemImage: "square.and.arrow.up")
                        }
                    }
                }

                // Recent Completed Sparks Log
                Section("Completed Sparks (\(filteredLogs.count))") {
                    if filteredLogs.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("No sparks logged for \(notifier.selectedTab.rawValue.lowercased()).")
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            Text("Tap Done! on the card above or respond to an hourly notification to log your class's first spark.")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 4)
                    } else {
                        ForEach(filteredLogs) { log in
                            HStack(spacing: 10) {
                                Image(systemName: log.category.iconName)
                                    .font(.subheadline)
                                    .foregroundStyle(log.category.color)
                                    .frame(width: 22)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(log.activityTitle)
                                        .font(.body.weight(.medium))
                                    Text(log.category.shortName)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Text("\(log.durationMinutes)m")
                                    .font(.caption.bold())
                                    .foregroundStyle(log.category.color)
                                    .monospacedDigit()

                                Text(log.timestamp.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .frame(width: 112, alignment: .trailing)
                            }
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                modelContext.delete(filteredLogs[index])
                            }
                            try? modelContext.save()
                            notifier.lastLoggedChangeToken = UUID()
                            notifier.updateAfternoonSummaryNotification()
                        }
                    }
                }
            }
            .navigationTitle("ClassSpark")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    HStack(spacing: 14) {
                        Button {
                            showingLibrarySheet = true
                        } label: {
                            Image(systemName: "books.vertical")
                        }
                        .accessibilityLabel("Activity Library")

                        Button {
                            showingStoreSheet = true
                        } label: {
                            Image(systemName: "bag")
                        }
                        .accessibilityLabel("Spark Pack Store")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSettingsSheet = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("School Schedule & Settings")
                }
            }
            .onAppear {
                notifier.requestAuthorizationAndRefresh()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    notifier.requestAuthorizationAndRefresh()
                }
            }
            .sheet(isPresented: $showingQuickLogSheet) {
                QuickLogSheet(
                    activities: notifier.allActivities,
                    initialCategory: quickLogCategory
                ) { activity in
                    logActivity(activity, rollNext: false)
                }
            }
            .sheet(isPresented: $showingSettingsSheet) {
                ScheduleSettingsSheet()
                    .presentationDetents([.large])
            }
            .sheet(isPresented: $showingLibrarySheet) {
                ActivityLibrarySheet()
            }
            .sheet(isPresented: $showingStoreSheet) {
                SparkStoreSheet()
            }
            .overlay(alignment: .bottom) {
                if let entry = lastLoggedUndoEntry {
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text("Logged \"\(entry.activity.title)\"")
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                        Spacer(minLength: 8)
                        Button("Undo") {
                            undoLastLoggedSpark()
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(.teal)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .black.opacity(0.14), radius: 10, y: 4)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }
}
