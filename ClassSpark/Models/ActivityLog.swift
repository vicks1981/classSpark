import Foundation
import SwiftData

@Model
final class ActivityLog {
    var id: UUID
    var activityTitle: String
    var categoryKey: String
    var durationMinutes: Int
    var timestamp: Date

    init(
        activityTitle: String,
        categoryKey: String,
        durationMinutes: Int,
        timestamp: Date = .now
    ) {
        self.id = UUID()
        self.activityTitle = activityTitle
        self.categoryKey = categoryKey
        self.durationMinutes = durationMinutes
        self.timestamp = timestamp
    }

    var category: ActivityCategory {
        ActivityCategory(rawValue: categoryKey) ?? .teamwork
    }
}
