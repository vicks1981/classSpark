import SwiftUI
import SwiftData
import UserNotifications
import WidgetKit

@MainActor
final class NotificationManager: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()

    @Published var isAuthorized = false
    @Published var authorizationChecked = false
    @Published var selectedTab: Timeframe = .today
    @Published var lastLoggedChangeToken = UUID()
    @Published var selectedAgeBands: Set<AgeBand> = AgeBand.defaultSelection
    @Published var enabledCategories: Set<ActivityCategory> = Set(ActivityCategory.allCases)
    @Published var disabledActivityIDs: Set<String> = []
    @Published var disabledPackIDs: Set<String> = []
    @Published var customActivities: [ClassroomActivity] = []
    @Published var pendingImportPack: SparkPack?
    @Published var importErrorMessage: String?
    @Published var nextScheduledPrompt: ScheduledPromptInfo?
    @Published var pendingPromptCount: Int = 0
    @Published var testBannerMessage: String?

    /// The live "Current Spark" shown on the teacher's dashboard card so she can read it out loud,
    /// run its timer, roll another, or mark it Done immediately.
    @Published var currentSpark: ClassroomActivity = ActivityCatalog.builtIn[0]

    // School-day defaults persisted in UserDefaults
    @Published var startHour: Int = 8
    @Published var endHour: Int = 15
    @Published var dailyGoalActivities: Int = 5
    @Published var pauseRestOfToday: Bool = false
    @Published var activeWeekdays: Set<Int> = Weekday.schoolDays
    @Published var hasCompletedOnboarding: Bool = false

    let sparkCategoryID = "CLASS_SPARK_PROMPT_CATEGORY"
    let summaryCategoryID = "AFTERNOON_SUMMARY_CATEGORY"
    let doneActionID = "DONE_ACTION"
    let rollAgainActionID = "ROLL_AGAIN_ACTION"
    let skipActionID = "SKIP_ACTION"

    private let loggedIDsKey = "ClassSpark.LoggedNotificationIDs.v1"
    private let selectedAgeBandsKey = "ClassSpark.SelectedAgeBands.v1"
    private let enabledCategoriesKey = "ClassSpark.EnabledCategories.v1"
    private let disabledActivityIDsKey = "ClassSpark.DisabledActivityIDs.v1"
    private let disabledPackIDsKey = "ClassSpark.DisabledPackIDs.v1"
    private let customActivitiesKey = "ClassSpark.CustomActivities.v1"
    private let startHourKey = "ClassSpark.StartHour.v1"
    private let endHourKey = "ClassSpark.EndHour.v1"
    private let dailyGoalKey = "ClassSpark.DailyGoalActivities.v1"
    private let pausedDateKey = "ClassSpark.PausedDateString.v1"
    private let activeWeekdaysKey = "ClassSpark.ActiveWeekdays.v1"
    private let onboardingCompletedKey = "ClassSpark.OnboardingCompleted.v1"

    private var needsInitialReschedule = false
    private var scheduleTask: Task<Void, Never>?

    /// Built-in starter sparks filtered for the teacher's selected Elementary grade band(s).
    var starterActivitiesForSelectedGrades: [ClassroomActivity] {
        ActivityCatalog.builtIn(for: selectedAgeBands)
    }

    /// StoreKit-purchased packs currently unlocked for this Apple Account.
    var unlockedStorePacks: [StorePackDefinition] {
        PackStoreManager.shared.unlockedStorePacks
    }

    /// Full ordered catalog combining selected grade-band starters, unlocked store packs, and custom activities.
    var allActivities: [ClassroomActivity] {
        ActivityCatalog.allActivities(
            ageBands: selectedAgeBands,
            unlockedStoreActivities: PackStoreManager.shared.unlockedStoreActivities,
            customActivities: customActivities
        )
    }

    /// Human-readable label for the selected grade band(s), e.g. "Grades 1–2" or "Pre-K / K · Grades 1–2".
    var selectedAgeBandsLabel: String {
        let ordered = AgeBand.allCases.filter { selectedAgeBands.contains($0) }
        if ordered.count == AgeBand.allCases.count {
            return "All Elementary (Pre-K–5)"
        }
        if ordered.count == 1, let single = ordered.first {
            return single.displayName
        }
        return ordered.map(\.shortName).joined(separator: " · ")
    }

    /// Custom activities added individually (not belonging to an imported pack).
    var standaloneCustomActivities: [ClassroomActivity] {
        customActivities.filter { $0.packId == nil }
    }

    /// Imported Spark Packs grouped cleanly in installation order.
    var installedPacks: [InstalledPackSummary] {
        var order: [String] = []
        var grouped: [String: (name: String, items: [ClassroomActivity])] = [:]
        for item in customActivities {
            guard let packId = item.packId else { continue }
            if grouped[packId] == nil {
                order.append(packId)
                grouped[packId] = (name: item.packName ?? "Imported Pack", items: [item])
            } else {
                grouped[packId]?.items.append(item)
            }
        }
        return order.compactMap { id in
            guard let entry = grouped[id] else { return nil }
            return InstalledPackSummary(packId: id, name: entry.name, activities: entry.items)
        }
    }

    /// Active pool eligible for hourly prompts and Roll Again.
    var activeActivities: [ClassroomActivity] {
        let filtered = allActivities.filter { activity in
            let packActive = activity.packId.map { !disabledPackIDs.contains($0) } ?? true
            return packActive &&
                enabledCategories.contains(activity.category) &&
                !disabledActivityIDs.contains(activity.id)
        }
        return filtered.isEmpty ? ActivityCatalog.builtIn : filtered
    }

    override private init() {
        super.init()
        loadPersistedSettings()
        currentSpark = activeActivities.randomElement() ?? ActivityCatalog.builtIn[0]
        PackStoreManager.shared.onEntitlementsChanged = { [weak self] in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.objectWillChange.send()
                self.scheduleRollingPrompts(forceReschedule: true)
            }
        }
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        registerCategories()
    }

    private func loadPersistedSettings() {
        let defaults = UserDefaults.standard

        if let data = defaults.data(forKey: customActivitiesKey),
           let decoded = try? JSONDecoder().decode([ClassroomActivity].self, from: data) {
            customActivities = decoded
        }

        if let savedBands = defaults.stringArray(forKey: selectedAgeBandsKey) {
            let validBands = Set(savedBands.compactMap(AgeBand.init(rawValue:)))
            selectedAgeBands = validBands.isEmpty ? AgeBand.defaultSelection : validBands
        } else {
            selectedAgeBands = AgeBand.defaultSelection
        }

        if let savedCategoryRaw = defaults.stringArray(forKey: enabledCategoriesKey) {
            let valid = Set(savedCategoryRaw.compactMap(ActivityCategory.init(rawValue:)))
            enabledCategories = valid.isEmpty ? Set(ActivityCategory.allCases) : valid
        } else {
            enabledCategories = Set(ActivityCategory.allCases)
            defaults.set(ActivityCategory.allCases.map(\.rawValue), forKey: enabledCategoriesKey)
            needsInitialReschedule = true
        }

        if let savedDisabled = defaults.stringArray(forKey: disabledActivityIDsKey) {
            disabledActivityIDs = Set(savedDisabled)
        }

        if let savedDisabledPacks = defaults.stringArray(forKey: disabledPackIDsKey) {
            disabledPackIDs = Set(savedDisabledPacks)
        }

        hasCompletedOnboarding = defaults.bool(forKey: onboardingCompletedKey)

        let rawStart = defaults.object(forKey: startHourKey) != nil ? defaults.integer(forKey: startHourKey) : 8
        let rawEnd = defaults.object(forKey: endHourKey) != nil ? defaults.integer(forKey: endHourKey) : 15
        let hourBounds = PromptSchedulerLogic.clampedActiveHours(start: rawStart, end: rawEnd)
        startHour = hourBounds.start
        endHour = hourBounds.end

        let storedGoal = defaults.integer(forKey: dailyGoalKey)
        dailyGoalActivities = storedGoal >= 1 ? storedGoal : 5

        if let savedDays = defaults.array(forKey: activeWeekdaysKey) as? [Int], !savedDays.isEmpty {
            activeWeekdays = Set(savedDays).intersection(Weekday.allDays)
        } else {
            activeWeekdays = Weekday.schoolDays
        }

        let pausedDate = defaults.string(forKey: pausedDateKey) ?? ""
        pauseRestOfToday = (pausedDate == PromptSchedulerLogic.dateKey(for: .now))
    }

    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingCompletedKey)
        requestAuthorizationAndRefresh()
    }

    func rollCurrentSpark(preferredCategory: ActivityCategory? = nil) {
        currentSpark = PromptSchedulerLogic.pickActivityForRollAgain(
            excluding: currentSpark.title,
            activePool: activeActivities,
            preferredCategory: preferredCategory
        )
    }

    func refreshPauseStateForCurrentDay() {
        let pausedDate = UserDefaults.standard.string(forKey: pausedDateKey) ?? ""
        let shouldPause = (pausedDate == PromptSchedulerLogic.dateKey(for: .now))
        if pauseRestOfToday != shouldPause {
            pauseRestOfToday = shouldPause
        }
    }

    func setPauseRestOfToday(_ paused: Bool) {
        pauseRestOfToday = paused
        UserDefaults.standard.set(
            paused ? PromptSchedulerLogic.dateKey(for: .now) : "",
            forKey: pausedDateKey
        )
        scheduleRollingPrompts(forceReschedule: true)
        updateAfternoonSummaryNotification()
    }

    func updateActiveHours(start newStart: Int, end newEnd: Int) {
        let bounds = PromptSchedulerLogic.clampedActiveHours(start: newStart, end: newEnd)
        startHour = bounds.start
        endHour = bounds.end
        UserDefaults.standard.set(bounds.start, forKey: startHourKey)
        UserDefaults.standard.set(bounds.end, forKey: endHourKey)
        scheduleRollingPrompts(forceReschedule: true)
    }

    func updateDailyGoal(_ newGoal: Int) {
        let clamped = max(1, min(15, newGoal))
        dailyGoalActivities = clamped
        UserDefaults.standard.set(clamped, forKey: dailyGoalKey)
        syncWidgetSnapshot()
    }

    func updateActiveWeekdays(_ weekdays: Set<Int>) {
        let valid = weekdays.intersection(Weekday.allDays)
        guard !valid.isEmpty else { return }
        activeWeekdays = valid
        UserDefaults.standard.set(Array(valid).sorted(), forKey: activeWeekdaysKey)
        scheduleRollingPrompts(forceReschedule: true)
    }

    func updateSelectedAgeBands(_ bands: Set<AgeBand>) {
        guard !bands.isEmpty else { return }
        selectedAgeBands = bands
        UserDefaults.standard.set(bands.map(\.rawValue).sorted(), forKey: selectedAgeBandsKey)
        if !currentSpark.matches(ageBands: bands) && !currentSpark.isPurchasedStoreActivity {
            rollCurrentSpark()
        }
        scheduleRollingPrompts(forceReschedule: true)
    }

    func toggleAgeBand(_ band: AgeBand) {
        var next = selectedAgeBands
        if next.contains(band) {
            guard next.count > 1 else { return }
            next.remove(band)
        } else {
            next.insert(band)
        }
        updateSelectedAgeBands(next)
    }

    func isCategoryEnabled(_ category: ActivityCategory) -> Bool {
        enabledCategories.contains(category)
    }

    func toggleCategory(_ category: ActivityCategory) {
        if enabledCategories.contains(category) {
            guard enabledCategories.count > 1 else { return }
            enabledCategories.remove(category)
        } else {
            enabledCategories.insert(category)
        }
        UserDefaults.standard.set(enabledCategories.map(\.rawValue), forKey: enabledCategoriesKey)
        if !enabledCategories.contains(currentSpark.category) {
            rollCurrentSpark()
        }
        scheduleRollingPrompts(forceReschedule: true)
    }

    func isActivityEnabled(_ activity: ClassroomActivity) -> Bool {
        let packActive = activity.packId.map { !disabledPackIDs.contains($0) } ?? true
        return packActive &&
            enabledCategories.contains(activity.category) &&
            !disabledActivityIDs.contains(activity.id)
    }

    /// Explains why an activity is currently inactive due to a paused parent pack or category.
    func inactiveParentReason(for activity: ClassroomActivity) -> String? {
        if let packId = activity.packId, disabledPackIDs.contains(packId) {
            return "Pack paused"
        }
        if !enabledCategories.contains(activity.category) {
            return "\(activity.category.shortName) paused"
        }
        return nil
    }

    func isPackEnabled(_ packId: String) -> Bool {
        !disabledPackIDs.contains(packId)
    }

    func togglePack(_ packId: String) {
        if disabledPackIDs.contains(packId) {
            disabledPackIDs.remove(packId)
        } else {
            // Ensure at least one activity remains active across the app
            let remaining = allActivities.filter { activity in
                let packActive = activity.packId.map { $0 != packId && !disabledPackIDs.contains($0) } ?? true
                return packActive &&
                    enabledCategories.contains(activity.category) &&
                    !disabledActivityIDs.contains(activity.id)
            }
            guard !remaining.isEmpty else { return }
            disabledPackIDs.insert(packId)
        }
        UserDefaults.standard.set(Array(disabledPackIDs), forKey: disabledPackIDsKey)
        if currentSpark.packId == packId && disabledPackIDs.contains(packId) {
            rollCurrentSpark()
        }
        scheduleRollingPrompts(forceReschedule: true)
    }

    func handleIncomingURL(_ url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                url.stopAccessingSecurityScopedResource()
            }
        }
        do {
            let data = try Data(contentsOf: url)
            let fallbackName = url.deletingPathExtension().lastPathComponent
                .replacingOccurrences(of: "-", with: " ")
                .replacingOccurrences(of: "_", with: " ")
            let pack = try SparkPackCodec.decode(from: data, fallbackName: fallbackName)
            pendingImportPack = pack
            importErrorMessage = nil
        } catch let err as SparkPackError {
            importErrorMessage = err.localizedDescription
        } catch {
            importErrorMessage = "Could not open that file: \(error.localizedDescription)"
        }
    }

    func previewClipboardPack(_ rawText: String?) {
        guard let trimmed = rawText?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty,
              let data = trimmed.data(using: .utf8) else {
            importErrorMessage = "Your clipboard is empty. Copy a Spark Pack JSON first, then try again."
            return
        }
        do {
            let pack = try SparkPackCodec.decode(from: data, fallbackName: "Pasted Spark Pack")
            pendingImportPack = pack
            importErrorMessage = nil
        } catch let err as SparkPackError {
            importErrorMessage = err.localizedDescription
        } catch {
            importErrorMessage = SparkPackError.invalidFormat.localizedDescription
        }
    }

    @discardableResult
    func importPack(_ pack: SparkPack) -> SparkPackImportPlan {
        let plan = SparkPackCodec.makeImportPlan(pack: pack, existingActivities: allActivities)
        if !plan.newActivities.isEmpty {
            customActivities.append(contentsOf: plan.newActivities)
            persistCustomActivities()

            for item in plan.newActivities {
                enabledCategories.insert(item.category)
            }
            UserDefaults.standard.set(enabledCategories.map(\.rawValue), forKey: enabledCategoriesKey)
        }

        disabledPackIDs.remove(pack.packId)
        UserDefaults.standard.set(Array(disabledPackIDs), forKey: disabledPackIDsKey)
        scheduleRollingPrompts(forceReschedule: true)
        return plan
    }

    func deletePack(packId: String) {
        let removedIDs = Set(customActivities.filter { $0.packId == packId }.map(\.id))
        guard !removedIDs.isEmpty else { return }

        customActivities.removeAll { $0.packId == packId }
        disabledActivityIDs.subtract(removedIDs)
        disabledPackIDs.remove(packId)
        UserDefaults.standard.set(Array(disabledActivityIDs), forKey: disabledActivityIDsKey)
        UserDefaults.standard.set(Array(disabledPackIDs), forKey: disabledPackIDsKey)
        persistCustomActivities()

        if removedIDs.contains(currentSpark.id) {
            rollCurrentSpark()
        }
        scheduleRollingPrompts(forceReschedule: true)
    }

    func exportPackFileURL(
        name: String,
        description: String? = nil,
        activities: [ClassroomActivity]
    ) -> URL? {
        guard !activities.isEmpty else { return nil }
        let pack = SparkPackCodec.makeExportPack(name: name, description: description, activities: activities)
        guard let data = try? SparkPackCodec.encode(pack) else { return nil }
        let filename = SparkPackCodec.safeFilename(for: name)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    func toggleActivity(_ activity: ClassroomActivity) {
        if !isActivityEnabled(activity) {
            // Re-enable the activity and any paused parent pack/category so tapping an unchecked spark always turns it ON.
            disabledActivityIDs.remove(activity.id)
            if let packId = activity.packId, disabledPackIDs.contains(packId) {
                disabledPackIDs.remove(packId)
                UserDefaults.standard.set(Array(disabledPackIDs), forKey: disabledPackIDsKey)
            }
            if !enabledCategories.contains(activity.category) {
                enabledCategories.insert(activity.category)
                UserDefaults.standard.set(enabledCategories.map(\.rawValue), forKey: enabledCategoriesKey)
            }
        } else {
            guard activeActivities.count > 1 else { return }
            disabledActivityIDs.insert(activity.id)
        }
        UserDefaults.standard.set(Array(disabledActivityIDs), forKey: disabledActivityIDsKey)
        if disabledActivityIDs.contains(currentSpark.id) {
            rollCurrentSpark()
        }
        scheduleRollingPrompts(forceReschedule: true)
    }

    func addCustomActivity(_ activity: ClassroomActivity) {
        let trimmed = activity.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        guard !allActivities.contains(where: { $0.title.caseInsensitiveCompare(trimmed) == .orderedSame }) else { return }

        var cleaned = activity
        cleaned.title = trimmed
        cleaned.isCustom = true
        customActivities.append(cleaned)
        persistCustomActivities()

        enabledCategories.insert(cleaned.category)
        UserDefaults.standard.set(enabledCategories.map(\.rawValue), forKey: enabledCategoriesKey)
        scheduleRollingPrompts(forceReschedule: true)
    }

    func deleteCustomActivity(id: String) {
        guard let idx = customActivities.firstIndex(where: { $0.id == id }) else { return }
        let removed = customActivities.remove(at: idx)
        disabledActivityIDs.remove(removed.id)
        UserDefaults.standard.set(Array(disabledActivityIDs), forKey: disabledActivityIDsKey)
        persistCustomActivities()
        if currentSpark.id == removed.id {
            rollCurrentSpark()
        }
        scheduleRollingPrompts(forceReschedule: true)
    }

    private func persistCustomActivities() {
        if let data = try? JSONEncoder().encode(customActivities) {
            UserDefaults.standard.set(data, forKey: customActivitiesKey)
        }
    }

    func requestAuthorizationAndRefresh() {
        refreshPauseStateForCurrentDay()
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            Task { @MainActor in
                let settings = await UNUserNotificationCenter.current().notificationSettings()
                let effectivelyAuthorized = granted ||
                    settings.authorizationStatus == .authorized ||
                    settings.authorizationStatus == .provisional
                self.isAuthorized = effectivelyAuthorized
                self.authorizationChecked = true

                if effectivelyAuthorized {
                    let force = self.needsInitialReschedule
                    self.needsInitialReschedule = false
                    await self.scheduleRollingPromptsAsync(forceReschedule: force)
                    await self.updateAfternoonSummaryNotificationAsync()
                } else {
                    self.nextScheduledPrompt = nil
                    self.pendingPromptCount = 0
                }
            }
        }
    }

    private func registerCategories() {
        let doneAction = UNNotificationAction(identifier: doneActionID, title: "Done", options: [])
        let rollAgainAction = UNNotificationAction(identifier: rollAgainActionID, title: "Roll Again", options: [])
        let skipAction = UNNotificationAction(identifier: skipActionID, title: "Skip", options: [])

        let sparkCategory = UNNotificationCategory(
            identifier: sparkCategoryID,
            actions: [doneAction, rollAgainAction, skipAction],
            intentIdentifiers: [],
            options: []
        )

        let summaryCategory = UNNotificationCategory(
            identifier: summaryCategoryID,
            actions: [],
            intentIdentifiers: [],
            options: []
        )

        UNUserNotificationCenter.current().setNotificationCategories([sparkCategory, summaryCategory])
    }

    func scheduleRollingPrompts(forceReschedule: Bool = false) {
        scheduleTask?.cancel()
        scheduleTask = Task { @MainActor in
            await scheduleRollingPromptsAsync(forceReschedule: forceReschedule)
        }
    }

    func scheduleRollingPromptsAsync(forceReschedule: Bool = false) async {
        refreshPauseStateForCurrentDay()
        let center = UNUserNotificationCenter.current()
        let requests = await center.pendingNotificationRequests()

        let calendar = Calendar.current
        let now = Date.now
        let todayPrefix = "spark-\(PromptSchedulerLogic.dateKey(for: now, calendar: calendar))-"

        if forceReschedule {
            let sparkIDs = requests.map(\.identifier).filter { $0.hasPrefix("spark-") }
            center.removePendingNotificationRequests(withIdentifiers: sparkIDs)
            let remainingIDs = Set(requests.map(\.identifier)).subtracting(sparkIDs)
            await enqueueFourDaySchedule(existingIDs: remainingIDs)
        } else {
            if pauseRestOfToday {
                let todaysSparkIDs = requests.map(\.identifier).filter { $0.hasPrefix(todayPrefix) }
                if !todaysSparkIDs.isEmpty {
                    center.removePendingNotificationRequests(withIdentifiers: todaysSparkIDs)
                }
            }
            let existingIDs = Set(requests.map(\.identifier))
            await enqueueFourDaySchedule(existingIDs: existingIDs)
        }

        await refreshUpcomingPromptPreview()
    }

    private func enqueueFourDaySchedule(existingIDs: Set<String>) async {
        let center = UNUserNotificationCenter.current()
        let calendar = Calendar.current
        let now = Date.now
        let loggedIDs = Set(UserDefaults.standard.stringArray(forKey: loggedIDsKey) ?? [])

        let slots = PromptSchedulerLogic.planRollingSlots(
            now: now,
            dayCount: 4,
            startHour: startHour,
            endHour: endHour,
            activePool: activeActivities,
            activeWeekdays: activeWeekdays,
            pauseRestOfToday: pauseRestOfToday,
            existingIDs: existingIDs,
            loggedIDs: loggedIDs,
            calendar: calendar
        )

        for slot in slots {
            if Task.isCancelled { return }
            let activity = slot.activity
            let content = UNMutableNotificationContent()
            content.title = "ClassSpark · \(activity.category.shortName) (\(activity.durationLabel))"
            content.subtitle = activity.title
            content.body = activity.instructions
            content.sound = .default
            content.categoryIdentifier = sparkCategoryID
            content.userInfo = [
                "title": activity.title,
                "category": activity.category.rawValue,
                "duration": activity.durationMinutes,
                "instructions": activity.instructions
            ]

            let trigger = UNCalendarNotificationTrigger(dateMatching: slot.dateComponents, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: slot.identifier, content: content, trigger: trigger))
        }

        // Future afternoon wrap-ups (15 minutes after endHour) for days 1..3
        for dayOffset in 1..<4 {
            if Task.isCancelled { return }
            guard let targetDate = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }
            let weekday = calendar.component(.weekday, from: targetDate)
            if !activeWeekdays.contains(weekday) { continue }

            let year = calendar.component(.year, from: targetDate)
            let month = calendar.component(.month, from: targetDate)
            let day = calendar.component(.day, from: targetDate)
            let id = "summary-\(year)-\(month)-\(day)"
            if existingIDs.contains(id) { continue }

            var summaryComp = DateComponents()
            summaryComp.year = year
            summaryComp.month = month
            summaryComp.day = day
            summaryComp.hour = endHour
            summaryComp.minute = 25

            let content = UNMutableNotificationContent()
            content.title = "Classroom Wrap-Up"
            content.body = "Tap to see today's teamwork, brain breaks, and creative sparks!"
            content.sound = .default
            content.categoryIdentifier = summaryCategoryID

            let trigger = UNCalendarNotificationTrigger(dateMatching: summaryComp, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        }
    }

    func refreshUpcomingPromptPreview() async {
        let center = UNUserNotificationCenter.current()
        let requests = await center.pendingNotificationRequests()
        let now = Date.now

        var upcoming: [ScheduledPromptInfo] = []
        for req in requests where req.identifier.hasPrefix("spark-") {
            guard let calTrigger = req.trigger as? UNCalendarNotificationTrigger,
                  let nextDate = calTrigger.nextTriggerDate(),
                  nextDate > now else { continue }
            let info = req.content.userInfo
            let title = (info["title"] as? String) ?? "Classroom Spark"
            let catKey = (info["category"] as? String) ?? ActivityCategory.teamwork.rawValue
            let category = ActivityCategory(rawValue: catKey) ?? .teamwork
            let duration = (info["duration"] as? Int) ?? (info["duration"] as? NSNumber)?.intValue ?? 3
            let instructions = (info["instructions"] as? String) ?? req.content.body
            upcoming.append(
                ScheduledPromptInfo(
                    identifier: req.identifier,
                    fireDate: nextDate,
                    activityTitle: title,
                    category: category,
                    durationMinutes: duration,
                    instructions: instructions
                )
            )
        }

        upcoming.sort { $0.fireDate < $1.fireDate }
        pendingPromptCount = upcoming.count
        nextScheduledPrompt = upcoming.first
        syncWidgetSnapshot()
    }

    func syncWidgetSnapshot() {
        let context = SharedDatabase.container.mainContext
        let allLogs = (try? context.fetch(FetchDescriptor<ActivityLog>())) ?? []
        let todaysCount = StreakCalculator.filterLogs(allLogs, timeframe: .today).count
        let streak = StreakCalculator.activeDayStreak(
            timestamps: allLogs.map(\.timestamp),
            activeWeekdays: activeWeekdays
        )

        let snapshot = WidgetSnapshot(
            todaysCount: todaysCount,
            dailyGoal: dailyGoalActivities,
            streakDays: streak,
            nextActivityTitle: nextScheduledPrompt?.activityTitle ?? currentSpark.title,
            nextCategoryKey: nextScheduledPrompt?.category.rawValue ?? currentSpark.category.rawValue,
            nextDurationMinutes: nextScheduledPrompt?.durationMinutes ?? currentSpark.durationMinutes,
            nextFireDate: nextScheduledPrompt?.fireDate,
            updatedAt: .now
        )
        if let encoded = try? JSONEncoder().encode(snapshot) {
            SharedDatabase.sharedDefaults.set(encoded, forKey: WidgetSnapshot.storageKey)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    func updateAfternoonSummaryNotification() {
        Task { @MainActor in
            await updateAfternoonSummaryNotificationAsync()
        }
    }

    func updateAfternoonSummaryNotificationAsync() async {
        let context = SharedDatabase.container.mainContext
        let calendar = Calendar.current
        let now = Date.now
        let startOfDay = calendar.startOfDay(for: now)

        let descriptor = FetchDescriptor<ActivityLog>(
            predicate: #Predicate { $0.timestamp >= startOfDay }
        )
        let todaysLogs = (try? context.fetch(descriptor)) ?? []

        var totalsByCategory: [ActivityCategory: Int] = [:]
        for log in todaysLogs {
            totalsByCategory[log.category, default: 0] += 1
        }

        let summaryParts = ActivityCategory.allCases.compactMap { cat -> String? in
            guard let count = totalsByCategory[cat], count > 0 else { return nil }
            return "\(count) \(cat.shortName)"
        }

        let summaryText = summaryParts.isEmpty
            ? "No sparks logged yet today. Tap to browse activities or check your class streak!"
            : "Today (\(todaysLogs.count) sparks): \(summaryParts.joined(separator: ", ")). Great job today, class!"

        let year = calendar.component(.year, from: now)
        let month = calendar.component(.month, from: now)
        let day = calendar.component(.day, from: now)
        let todaySummaryID = "summary-\(year)-\(month)-\(day)"

        syncWidgetSnapshot()

        // Respect "No School / Pause Rest of Today" so afternoon wrap-ups don't fire on paused days.
        refreshPauseStateForCurrentDay()
        if pauseRestOfToday {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [todaySummaryID])
            return
        }

        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = endHour
        components.minute = 25

        guard let fireDate = calendar.date(from: components), fireDate > now else { return }

        let content = UNMutableNotificationContent()
        content.title = "Classroom Wrap-Up"
        content.body = summaryText
        content.sound = .default
        content.categoryIdentifier = summaryCategoryID

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: todaySummaryID, content: content, trigger: trigger)

        try? await UNUserNotificationCenter.current().add(request)
    }

    func sendFiveSecondTestPrompt() {
        let activity = activeActivities.randomElement() ?? ActivityCatalog.builtIn[0]

        let content = UNMutableNotificationContent()
        content.title = "Test ClassSpark · \(activity.category.shortName) (\(activity.durationLabel))"
        content.subtitle = activity.title
        content.body = activity.instructions
        content.sound = .default
        content.categoryIdentifier = sparkCategoryID
        content.userInfo = [
            "title": activity.title,
            "category": activity.category.rawValue,
            "duration": activity.durationMinutes,
            "instructions": activity.instructions
        ]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(identifier: "test-\(UUID().uuidString)", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)

        withAnimation {
            testBannerMessage = "Test spark (\"\(activity.title)\") scheduled for 5s — lock your iPhone now to preview on Lock Screen or Apple Watch."
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 6_500_000_000)
            withAnimation {
                self.testBannerMessage = nil
            }
        }
    }

    func sendReRolledPromptAsync(excluding currentTitle: String?) async {
        let nextActivity = PromptSchedulerLogic.pickActivityForRollAgain(
            excluding: currentTitle,
            activePool: activeActivities
        )

        let content = UNMutableNotificationContent()
        content.title = "ClassSpark (New Pick) · \(nextActivity.durationLabel)"
        content.subtitle = nextActivity.title
        content.body = nextActivity.instructions
        content.sound = .default
        content.categoryIdentifier = sparkCategoryID
        content.userInfo = [
            "title": nextActivity.title,
            "category": nextActivity.category.rawValue,
            "duration": nextActivity.durationMinutes,
            "instructions": nextActivity.instructions
        ]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "reroll-\(UUID().uuidString)", content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    private func hasAlreadyLogged(notificationID: String) -> Bool {
        let logged = UserDefaults.standard.stringArray(forKey: loggedIDsKey) ?? []
        return logged.contains(notificationID)
    }

    private func markAsLogged(notificationID: String) {
        var logged = UserDefaults.standard.stringArray(forKey: loggedIDsKey) ?? []
        if !logged.contains(notificationID) {
            logged.append(notificationID)
            if logged.count > 200 {
                logged.removeFirst(logged.count - 200)
            }
            UserDefaults.standard.set(logged, forKey: loggedIDsKey)
        }
    }

    // MARK: UNUserNotificationCenterDelegate
    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let request = response.notification.request
        let notificationID = request.identifier
        let userInfo = request.content.userInfo
        let actionID = response.actionIdentifier
        let categoryID = request.content.categoryIdentifier

        let title = userInfo["title"] as? String
        let catKey = userInfo["category"] as? String
        let duration = (userInfo["duration"] as? Int) ?? (userInfo["duration"] as? NSNumber)?.intValue
        let instructions = userInfo["instructions"] as? String

        Task { @MainActor in
            if actionID == self.doneActionID, let title, let catKey, let duration {
                if !self.hasAlreadyLogged(notificationID: notificationID) {
                    self.markAsLogged(notificationID: notificationID)

                    let context = SharedDatabase.container.mainContext
                    let newLog = ActivityLog(
                        activityTitle: title,
                        categoryKey: catKey,
                        durationMinutes: duration,
                        timestamp: .now
                    )
                    context.insert(newLog)
                    try? context.save()

                    self.lastLoggedChangeToken = UUID()
                }
                await self.updateAfternoonSummaryNotificationAsync()
                await self.scheduleRollingPromptsAsync()
            } else if categoryID == self.sparkCategoryID && actionID == UNNotificationDefaultActionIdentifier,
                      let title, let catKey, let duration {
                // Tapping the notification opens the app directly to that Spark Card so the teacher
                // can read the instructions aloud and start the built-in countdown timer.
                let matched = ActivityCatalog.activity(
                    named: title,
                    ageBands: Set(AgeBand.allCases),
                    unlockedStoreActivities: PackStoreManager.shared.unlockedStoreActivities,
                    customActivities: self.customActivities
                )
                    ?? ClassroomActivity(
                        title: title,
                        category: ActivityCategory(rawValue: catKey) ?? .teamwork,
                        durationMinutes: duration,
                        instructions: instructions ?? request.content.body
                    )
                self.currentSpark = matched
                self.selectedTab = .today
            } else if actionID == self.rollAgainActionID {
                await self.sendReRolledPromptAsync(excluding: title)
                await self.refreshUpcomingPromptPreview()
            } else if categoryID == self.summaryCategoryID {
                self.selectedTab = .week
            } else if actionID == self.skipActionID {
                await self.refreshUpcomingPromptPreview()
            }
            completionHandler()
        }
    }
}
