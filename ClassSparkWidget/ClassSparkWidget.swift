import WidgetKit
import SwiftUI

// MARK: - Shared Snapshot Reader (matches main app's WidgetSnapshot)
struct SharedWidgetSnapshot: Codable {
    static let appGroupID = "group.com.classspark.app"
    static let storageKey = "ClassSpark.WidgetSnapshot.v1"

    let todaysCount: Int
    let dailyGoal: Int
    let streakDays: Int
    let nextActivityTitle: String?
    let nextCategoryKey: String?
    let nextDurationMinutes: Int?
    let nextFireDate: Date?
    let updatedAt: Date

    static func load() -> SharedWidgetSnapshot {
        let defaults = UserDefaults(suiteName: appGroupID) ?? .standard
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(SharedWidgetSnapshot.self, from: data) {
            return decoded
        }
        return SharedWidgetSnapshot(
            todaysCount: 0,
            dailyGoal: 5,
            streakDays: 0,
            nextActivityTitle: "Compliment Spark",
            nextCategoryKey: "teamwork",
            nextDurationMinutes: 2,
            nextFireDate: nil,
            updatedAt: .now
        )
    }

    static var placeholder: SharedWidgetSnapshot {
        SharedWidgetSnapshot(
            todaysCount: 3,
            dailyGoal: 5,
            streakDays: 8,
            nextActivityTitle: "Animal Parade",
            nextCategoryKey: "movement",
            nextDurationMinutes: 2,
            nextFireDate: Calendar.current.date(byAdding: .minute, value: 18, to: .now),
            updatedAt: .now
        )
    }

    var categoryColor: Color {
        switch nextCategoryKey {
        case "movement": return .orange
        case "creative": return .purple
        default: return .teal
        }
    }
}

// MARK: - Timeline Entry & Provider
struct ClassSparkEntry: TimelineEntry {
    let date: Date
    let snapshot: SharedWidgetSnapshot

    var progress: Double {
        let goal = max(1, snapshot.dailyGoal)
        return min(1.0, Double(snapshot.todaysCount) / Double(goal))
    }

    var goalMet: Bool {
        snapshot.todaysCount >= max(1, snapshot.dailyGoal)
    }
}

struct ClassSparkProvider: TimelineProvider {
    func placeholder(in context: Context) -> ClassSparkEntry {
        ClassSparkEntry(date: .now, snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (ClassSparkEntry) -> Void) {
        let snapshot = context.isPreview ? .placeholder : SharedWidgetSnapshot.load()
        completion(ClassSparkEntry(date: .now, snapshot: snapshot))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ClassSparkEntry>) -> Void) {
        let snapshot = SharedWidgetSnapshot.load()
        let entry = ClassSparkEntry(date: .now, snapshot: snapshot)

        let fallbackRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now.addingTimeInterval(1800)
        let nextRefresh: Date
        if let fire = snapshot.nextFireDate, fire > .now {
            nextRefresh = min(fire.addingTimeInterval(60), fallbackRefresh)
        } else {
            nextRefresh = fallbackRefresh
        }

        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

// MARK: - Widget Views
struct ClassSparkWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ClassSparkEntry

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        case .accessoryCircular:
            circularLockView
        case .accessoryRectangular:
            rectangularLockView
        case .accessoryInline:
            inlineLockView
        default:
            smallView
        }
    }

    private var accentColor: Color {
        entry.goalMet ? .green : .teal
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle()
                        .stroke(accentColor.opacity(0.2), lineWidth: 6)
                    Circle()
                        .trim(from: 0, to: entry.progress)
                        .stroke(accentColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(entry.snapshot.todaysCount)")
                        .font(.system(.headline, design: .rounded).bold())
                        .monospacedDigit()
                }
                .frame(width: 48, height: 48)

                Spacer()

                HStack(spacing: 3) {
                    Image(systemName: "flame.fill")
                        .font(.caption2)
                        .foregroundStyle(entry.snapshot.streakDays > 0 ? .orange : .secondary)
                    Text("\(entry.snapshot.streakDays)d")
                        .font(.caption.bold())
                        .foregroundStyle(entry.snapshot.streakDays > 0 ? .orange : .secondary)
                        .monospacedDigit()
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Color.orange.opacity(0.14))
                .clipShape(Capsule())
            }

            Spacer(minLength: 2)

            VStack(alignment: .leading, spacing: 2) {
                Text("Sparks \(entry.snapshot.todaysCount)/\(entry.snapshot.dailyGoal)")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()

                if let title = entry.snapshot.nextActivityTitle {
                    Text(title)
                        .font(.caption.bold())
                        .lineLimit(1)
                    if let fire = entry.snapshot.nextFireDate, fire > .now {
                        Text(fire, style: .time)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    } else if let mins = entry.snapshot.nextDurationMinutes {
                        Text("\(mins) min ready")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text(entry.goalMet ? "Class Goal Met!" : "Open ClassSpark")
                        .font(.caption.bold())
                        .foregroundStyle(entry.goalMet ? .green : .secondary)
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumView: some View {
        HStack(spacing: 16) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .stroke(accentColor.opacity(0.2), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: entry.progress)
                        .stroke(accentColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 1) {
                        Text("\(entry.snapshot.todaysCount)")
                            .font(.system(.title3, design: .rounded).bold())
                            .monospacedDigit()
                        Text("/ \(entry.snapshot.dailyGoal)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
                .frame(width: 78, height: 78)

                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.caption2)
                        .foregroundStyle(entry.snapshot.streakDays > 0 ? .orange : .secondary)
                    Text("\(entry.snapshot.streakDays)-day streak")
                        .font(.caption2.bold())
                        .foregroundStyle(entry.snapshot.streakDays > 0 ? .orange : .secondary)
                }
            }
            .frame(maxWidth: 110)

            VStack(alignment: .leading, spacing: 6) {
                Label("ClassSpark", systemImage: "sparkles")
                    .font(.caption.bold())
                    .foregroundStyle(accentColor)

                if let title = entry.snapshot.nextActivityTitle {
                    Text("Up Next")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text(title)
                        .font(.headline.bold())
                        .lineLimit(2)
                    HStack(spacing: 8) {
                        if let mins = entry.snapshot.nextDurationMinutes {
                            Label("\(mins) min", systemImage: "timer")
                                .font(.caption)
                                .foregroundStyle(entry.snapshot.categoryColor)
                        }
                        if let fire = entry.snapshot.nextFireDate, fire > .now {
                            Label {
                                Text(fire, style: .time)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            } icon: {
                                Image(systemName: "clock")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } else {
                    Text(entry.goalMet ? "Class Goal Complete!" : "Ready for a Class Spark")
                        .font(.subheadline.bold())
                    Text("Tap to call out a teamwork, movement, or creative spark.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            Spacer(minLength: 0)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var circularLockView: some View {
        ZStack {
            AccessoryWidgetBackground()
            Gauge(value: entry.progress) {
                Image(systemName: "sparkles")
            } currentValueLabel: {
                Text("\(entry.snapshot.todaysCount)")
                    .font(.system(.title3, design: .rounded).bold())
                    .minimumScaleFactor(0.6)
                    .monospacedDigit()
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .widgetAccentable()
        }
        .containerBackground(.clear, for: .widget)
    }

    private var rectangularLockView: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .font(.caption.bold())
                    Text("\(entry.snapshot.todaysCount)/\(entry.snapshot.dailyGoal) sparks")
                        .font(.caption.bold())
                        .monospacedDigit()
                    Spacer(minLength: 2)
                    Label("\(entry.snapshot.streakDays)d", systemImage: "flame.fill")
                        .font(.caption2.bold())
                        .labelStyle(.titleAndIcon)
                        .monospacedDigit()
                }
                .widgetAccentable()

                ProgressView(value: entry.progress)
                    .progressViewStyle(.linear)

                if let title = entry.snapshot.nextActivityTitle {
                    Text("Next: \(title)")
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                } else {
                    Text(entry.goalMet ? "Class Goal Met!" : "ClassSpark")
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .containerBackground(.clear, for: .widget)
    }

    private var inlineLockView: some View {
        Label(
            "\(entry.snapshot.todaysCount)/\(entry.snapshot.dailyGoal) sparks · \(entry.snapshot.streakDays)d",
            systemImage: "sparkles"
        )
        .containerBackground(.clear, for: .widget)
    }
}

// MARK: - Widget & Bundle Entry Point
struct ClassSparkWidget: Widget {
    let kind: String = "ClassSparkWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ClassSparkProvider()) { entry in
            ClassSparkWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("ClassSpark Progress")
        .description("Track your class's daily spark goal, school-day streak, and next classroom activity.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

@main
struct ClassSparkWidgetBundle: WidgetBundle {
    var body: some Widget {
        ClassSparkWidget()
    }
}
