import Foundation

struct DailyTrendPoint: Equatable, Identifiable {
    let date: Date
    let count: Int
    let totalMinutes: Int

    var id: Date { date }
}

enum StreakCalculator {
    /// Filter logs to the requested timeframe window relative to `referenceDate`.
    static func filterLogs(
        _ logs: [ActivityLog],
        timeframe: Timeframe,
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [ActivityLog] {
        let startOfToday = calendar.startOfDay(for: referenceDate)
        return logs.filter { log in
            switch timeframe {
            case .today:
                return calendar.isDate(log.timestamp, inSameDayAs: referenceDate)
            case .week:
                guard let sevenDayStart = calendar.date(byAdding: .day, value: -6, to: startOfToday) else {
                    return false
                }
                return log.timestamp >= sevenDayStart && log.timestamp <= referenceDate.addingTimeInterval(86_400)
            case .month:
                guard let thirtyDayStart = calendar.date(byAdding: .day, value: -29, to: startOfToday) else {
                    return false
                }
                return log.timestamp >= thirtyDayStart && log.timestamp <= referenceDate.addingTimeInterval(86_400)
            }
        }
    }

    /// Consecutive active-day class streak.
    /// Non-school days (weekdays outside `activeWeekdays`) do not break the streak if no activity was logged on them,
    /// so a Mon–Fri class preserves its streak seamlessly over the weekend.
    static func activeDayStreak(
        timestamps: [Date],
        activeWeekdays: Set<Int> = Weekday.schoolDays,
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> Int {
        let loggedDays = Set(timestamps.map { calendar.startOfDay(for: $0) })
        guard !loggedDays.isEmpty else { return 0 }

        let scheduledWeekdays = activeWeekdays.isEmpty ? Weekday.allDays : activeWeekdays
        let today = calendar.startOfDay(for: referenceDate)

        // Find starting cursor: today if logged, otherwise walk back past non-school days
        // (and allow at most one unlogged active day — today — if today hasn't happened yet).
        var cursor = today
        if !loggedDays.contains(today) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return 0 }
            cursor = yesterday

            // Skip any non-school days (e.g., Sunday/Saturday) while looking for the most recent school day
            var skipped = 0
            while !loggedDays.contains(cursor) && skipped < 7 {
                let wd = calendar.component(.weekday, from: cursor)
                if scheduledWeekdays.contains(wd) {
                    // Most recent scheduled school day was missed -> streak is 0
                    return 0
                }
                guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { return 0 }
                cursor = prev
                skipped += 1
            }

            if !loggedDays.contains(cursor) {
                return 0
            }
        }

        var streak = 0
        var safetySteps = 0
        while safetySteps < 4000 {
            safetySteps += 1
            if loggedDays.contains(cursor) {
                streak += 1
            } else {
                let wd = calendar.component(.weekday, from: cursor)
                if scheduledWeekdays.contains(wd) {
                    break
                }
                // Non-school day without a log does not break the streak
            }
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }

        return streak
    }

    /// Aggregate daily activity counts and total minutes for the Daily Trend chart.
    static func dailyTrendPoints(
        logs: [ActivityLog],
        dayCount: Int,
        referenceDate: Date = .now,
        calendar: Calendar = .current
    ) -> [DailyTrendPoint] {
        guard dayCount > 0 else { return [] }
        let today = calendar.startOfDay(for: referenceDate)
        var countsByDay: [Date: Int] = [:]
        var minutesByDay: [Date: Int] = [:]

        for log in logs {
            let day = calendar.startOfDay(for: log.timestamp)
            countsByDay[day, default: 0] += 1
            minutesByDay[day, default: 0] += log.durationMinutes
        }

        var points: [DailyTrendPoint] = []
        for offset in stride(from: -(dayCount - 1), through: 0, by: 1) {
            if let day = calendar.date(byAdding: .day, value: offset, to: today) {
                points.append(
                    DailyTrendPoint(
                        date: day,
                        count: countsByDay[day, default: 0],
                        totalMinutes: minutesByDay[day, default: 0]
                    )
                )
            }
        }
        return points
    }

    /// Generate RFC-4180 CSV export of classroom activity logs sorted newest first.
    static func generateCSV(logs: [ActivityLog]) -> String {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime]

        var rows = ["timestamp,activity,category,duration_minutes"]
        let sorted = logs.sorted { $0.timestamp > $1.timestamp }
        for log in sorted {
            let escapedTitle = csvEscape(log.activityTitle)
            let escapedCategory = csvEscape(log.category.displayName)
            rows.append("\(iso.string(from: log.timestamp)),\(escapedTitle),\(escapedCategory),\(log.durationMinutes)")
        }
        return rows.joined(separator: "\n") + "\n"
    }

    private static func csvEscape(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            return "\"\(value.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return value
    }

    static func formatHourShort(_ hour: Int) -> String {
        let h = ((hour + 11) % 12) + 1
        let suffix = hour >= 12 ? "PM" : "AM"
        return "\(h) \(suffix)"
    }

    static func formatHourClock(_ hour: Int) -> String {
        let h = ((hour + 11) % 12) + 1
        let suffix = hour >= 12 ? "PM" : "AM"
        return "\(h):00 \(suffix)"
    }
}
