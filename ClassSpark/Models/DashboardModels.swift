import Foundation

struct ScheduledPromptInfo: Equatable {
    let identifier: String
    let fireDate: Date
    let activityTitle: String
    let category: ActivityCategory
    let durationMinutes: Int
    let instructions: String
}

enum Timeframe: String, CaseIterable, Identifiable {
    case today = "Today"
    case week = "This Week"
    case month = "This Month"

    var id: String { rawValue }
}

enum ChartDisplayMode: String, CaseIterable, Identifiable {
    case byCategory = "By Category"
    case dailyTrend = "Daily Trend"

    var id: String { rawValue }
}

/// Calendar weekday representation matching Foundation's Calendar.component(.weekday, from:)
/// where Sunday = 1 through Saturday = 7.
enum Weekday: Int, CaseIterable, Identifiable, Codable {
    case sunday = 1
    case monday = 2
    case tuesday = 3
    case wednesday = 4
    case thursday = 5
    case friday = 6
    case saturday = 7

    var id: Int { rawValue }

    var shortSymbol: String {
        switch self {
        case .sunday: return "S"
        case .monday: return "M"
        case .tuesday: return "T"
        case .wednesday: return "W"
        case .thursday: return "T"
        case .friday: return "F"
        case .saturday: return "S"
        }
    }

    var threeLetterLabel: String {
        switch self {
        case .sunday: return "Sun"
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        }
    }

    static let allDays: Set<Int> = Set(allCases.map(\.rawValue))
    static let schoolDays: Set<Int> = [
        Weekday.monday.rawValue,
        Weekday.tuesday.rawValue,
        Weekday.wednesday.rawValue,
        Weekday.thursday.rawValue,
        Weekday.friday.rawValue
    ]
}

/// Lightweight snapshot synced to the App Group UserDefaults so the WidgetKit extension
/// can display today's class progress, streak, and next spark without heavy queries.
struct WidgetSnapshot: Codable, Equatable {
    static let storageKey = "ClassSpark.WidgetSnapshot.v1"

    let todaysCount: Int
    let dailyGoal: Int
    let streakDays: Int
    let nextActivityTitle: String?
    let nextCategoryKey: String?
    let nextDurationMinutes: Int?
    let nextFireDate: Date?
    let updatedAt: Date
}
