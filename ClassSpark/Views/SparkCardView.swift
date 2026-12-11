import SwiftUI
import Combine
import UIKit

struct SparkCardView: View {
    let activity: ClassroomActivity
    @Binding var filterCategory: ActivityCategory?
    let onComplete: (ClassroomActivity) -> Void
    let onRollAgain: (ActivityCategory?) -> Void

    @State private var remainingSeconds: Int = 180
    @State private var timerRunning = false
    @State private var timerCompleted = false

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var formattedCountdown: String {
        let mins = remainingSeconds / 60
        let secs = remainingSeconds % 60
        return String(format: "%d:%02d", mins, secs)
    }

    private func resetTimer(for item: ClassroomActivity) {
        timerRunning = false
        timerCompleted = false
        remainingSeconds = max(60, item.durationMinutes * 60)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Quick category mood filter pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    filterChip(title: "Any Mix", icon: "sparkles", color: .indigo, category: nil)
                    ForEach(ActivityCategory.allCases) { cat in
                        filterChip(title: cat.shortName, icon: cat.iconName, color: cat.color, category: cat)
                    }
                }
            }

            // Header: Category pill + Duration badge
            HStack {
                Label(activity.category.displayName, systemImage: activity.category.iconName)
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(activity.category.color.opacity(0.16))
                    .foregroundStyle(activity.category.color)
                    .clipShape(Capsule())

                Spacer()

                Label(activity.durationLabel, systemImage: "timer")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color(.tertiarySystemFill))
                    .clipShape(Capsule())
            }

            // Title & Read-Aloud Prompt
            VStack(alignment: .leading, spacing: 6) {
                Text(activity.title)
                    .font(.title2.bold())
                    .foregroundStyle(.primary)

                Text(activity.instructions)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Built-in Classroom Countdown Timer
            HStack(spacing: 10) {
                Button {
                    if timerCompleted {
                        resetTimer(for: activity)
                        timerRunning = true
                    } else {
                        timerRunning.toggle()
                    }
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: timerRunning ? "pause.fill" : (timerCompleted ? "arrow.counterclockwise" : "play.fill"))
                        Text(timerCompleted ? "Time's Up!" : formattedCountdown)
                            .monospacedDigit()
                            .fontWeight(.semibold)
                    }
                    .font(.subheadline)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(timerCompleted ? Color.green.opacity(0.18) : activity.category.color.opacity(0.14))
                    .foregroundStyle(timerCompleted ? .green : activity.category.color)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)

                if timerRunning || remainingSeconds != activity.durationMinutes * 60 {
                    Button {
                        resetTimer(for: activity)
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(8)
                            .background(Color(.tertiarySystemFill))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Reset timer")
                }

                Spacer()
            }

            // Primary Teacher Actions: Roll Again + Done
            HStack(spacing: 10) {
                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    onRollAgain(filterCategory)
                } label: {
                    Label("Roll Again", systemImage: "dice.fill")
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                }
                .buttonStyle(.bordered)
                .tint(activity.category.color)

                Button {
                    timerRunning = false
                    onComplete(activity)
                } label: {
                    Label("Done!", systemImage: "checkmark.circle.fill")
                        .font(.subheadline.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                }
                .buttonStyle(.borderedProminent)
                .tint(activity.category.color)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(activity.category.color.opacity(0.28), lineWidth: 1.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .onAppear {
            resetTimer(for: activity)
        }
        .onChange(of: activity.id) { _, _ in
            resetTimer(for: activity)
        }
        .onReceive(timer) { _ in
            guard timerRunning else { return }
            if remainingSeconds > 1 {
                remainingSeconds -= 1
            } else {
                remainingSeconds = 0
                timerRunning = false
                timerCompleted = true
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
        }
    }

    private func filterChip(title: String, icon: String, color: Color, category: ActivityCategory?) -> some View {
        let isSelected = filterCategory == category
        return Button {
            filterCategory = category
            if let category, activity.category != category {
                onRollAgain(category)
            }
        } label: {
            Label(title, systemImage: icon)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isSelected ? color : Color(.tertiarySystemFill))
                .foregroundStyle(isSelected ? .white : .secondary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
