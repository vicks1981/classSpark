import Foundation

struct PlannedPromptSlot: Equatable {
    let identifier: String
    let dateComponents: DateComponents
    let fireDate: Date
    let activity: ClassroomActivity
}

/// Pure scheduling logic decoupled from UNUserNotificationCenter for deterministic XCTest coverage.
enum PromptSchedulerLogic {
    static func dateKey(for date: Date, calendar: Calendar = .current) -> String {
        let y = calendar.component(.year, from: date)
        let m = calendar.component(.month, from: date)
        let d = calendar.component(.day, from: date)
        return "\(y)-\(m)-\(d)"
    }

    static func clampedActiveHours(start newStart: Int, end newEnd: Int) -> (start: Int, end: Int) {
        let clampedStart = Swift.max(6, Swift.min(18, newStart))
        let clampedEnd = Swift.max(clampedStart, Swift.min(20, newEnd))
        return (clampedStart, clampedEnd)
    }

    /// Selects a replacement classroom activity for the "Roll Again" action,
    /// guaranteeing a different activity whenever 2+ activities are active.
    static func pickActivityForRollAgain(
        excluding currentTitle: String?,
        activePool: [ClassroomActivity],
        preferredCategory: ActivityCategory? = nil,
        picker: ([ClassroomActivity]) -> ClassroomActivity? = { $0.randomElement() }
    ) -> ClassroomActivity {
        let basePool = activePool.isEmpty ? ActivityCatalog.builtIn : activePool
        let categoryFiltered: [ClassroomActivity]
        if let preferredCategory {
            let matching = basePool.filter { $0.category == preferredCategory }
            categoryFiltered = matching.isEmpty ? basePool : matching
        } else {
            categoryFiltered = basePool
        }

        let alternatives = categoryFiltered.filter { $0.title != currentTitle }
        let candidates = alternatives.isEmpty ? categoryFiltered : alternatives
        return picker(candidates) ?? ActivityCatalog.builtIn[0]
    }

    /// Generates up to `dayCount` rolling days of hourly classroom activity slots, respecting school hours,
    /// active school days, pause-for-today, already-scheduled IDs, and already-logged IDs.
    static func planRollingSlots(
        now: Date,
        dayCount: Int = 4,
        startHour: Int,
        endHour: Int,
        activePool: [ClassroomActivity],
        activeWeekdays: Set<Int>,
        pauseRestOfToday: Bool,
        existingIDs: Set<String>,
        loggedIDs: Set<String>,
        calendar: Calendar = .current,
        minuteProvider: () -> Int = { Int.random(in: 0...15) },
        activityProvider: ([ClassroomActivity]) -> ClassroomActivity = { $0.randomElement() ?? ActivityCatalog.builtIn[0] }
    ) -> [PlannedPromptSlot] {
        let pool = activePool.isEmpty ? ActivityCatalog.builtIn : activePool
        let weekdays = activeWeekdays.isEmpty ? Weekday.schoolDays : activeWeekdays
        let hourBounds = clampedActiveHours(start: startHour, end: endHour)

        var slots: [PlannedPromptSlot] = []
        var previousActivityTitle: String?

        for dayOffset in 0..<dayCount {
            if dayOffset == 0 && pauseRestOfToday {
                continue
            }
            guard let targetDate = calendar.date(byAdding: .day, value: dayOffset, to: now) else {
                continue
            }
            let weekday = calendar.component(.weekday, from: targetDate)
            if !weekdays.contains(weekday) {
                continue
            }

            let year = calendar.component(.year, from: targetDate)
            let month = calendar.component(.month, from: targetDate)
            let day = calendar.component(.day, from: targetDate)

            for hour in hourBounds.start...hourBounds.end {
                let id = "spark-\(year)-\(month)-\(day)-\(hour)"
                if existingIDs.contains(id) || loggedIDs.contains(id) {
                    continue
                }

                let minute = Swift.max(0, Swift.min(59, minuteProvider()))
                var components = DateComponents()
                components.year = year
                components.month = month
                components.day = day
                components.hour = hour
                components.minute = minute

                guard let fireDate = calendar.date(from: components), fireDate > now else {
                    continue
                }

                let nonRepeatingPool = pool.count > 1
                    ? pool.filter { $0.title != previousActivityTitle }
                    : pool
                let activity = activityProvider(nonRepeatingPool.isEmpty ? pool : nonRepeatingPool)
                previousActivityTitle = activity.title

                slots.append(
                    PlannedPromptSlot(
                        identifier: id,
                        dateComponents: components,
                        fireDate: fireDate,
                        activity: activity
                    )
                )
            }
        }

        return slots
    }
}
