import SwiftUI
import Combine
import UIKit

struct SparkCardView: View {
    let activity: ClassroomActivity
    @Binding var filterCategory: ActivityCategory?
    let onComplete: (ClassroomActivity) -> Void
    let onRollAgain: (ActivityCategory?) -> Void

    @Environment(\.scenePhase) private var scenePhase

    @State private var remainingSeconds: Int = 180
    @State private var timerEndDate: Date?
    @State private var timerRunning = false
    @State private var timerCompleted = false

    private let timer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    private var formattedCountdown: String {
        let mins = remainingSeconds / 60
        let secs = remainingSeconds % 60
        return String(format: "%d:%02d", mins, secs)
    }

    private func setIdleTimerDisabled(_ disabled: Bool) {
        UIApplication.shared.isIdleTimerDisabled = disabled
    }

    private func resetTimer(for item: ClassroomActivity) {
        timerRunning = false
        timerCompleted = false
        timerEndDate = nil
        remainingSeconds = max(60, item.durationMinutes * 60)
        setIdleTimerDisabled(false)
    }

    private func startTimer() {
        if timerCompleted || remainingSeconds <= 0 {
            remainingSeconds = max(60, activity.durationMinutes * 60)
            timerCompleted = false
        }
        timerEndDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        timerRunning = true
        setIdleTimerDisabled(true)
    }

    private func pauseTimer() {
        syncRemainingFromWallClock()
        timerEndDate = nil
        timerRunning = false
        setIdleTimerDisabled(false)
    }

    private func syncRemainingFromWallClock() {
        guard timerRunning, let endDate = timerEndDate else { return }
        let secondsLeft = Int(ceil(endDate.timeIntervalSinceNow))
        if secondsLeft > 0 {
            remainingSeconds = secondsLeft
        } else {
            remainingSeconds = 0
            timerEndDate = nil
            timerRunning = false
            timerCompleted = true
            setIdleTimerDisabled(false)
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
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

            // Optional Spark Pack source badge (so teachers see their purchased/imported packs in action)
            if let packName = activity.packName, !packName.isEmpty {
                Label(packName, systemImage: activity.isPurchasedStoreActivity ? "sparkles.rectangle.stack.fill" : "shippingbox.fill")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(.tertiarySystemFill).opacity(0.8))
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

            // Built-in Wall-Clock Classroom Countdown Timer
            HStack(spacing: 10) {
                Button {
                    if timerRunning {
                        pauseTimer()
                    } else {
                        startTimer()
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

                if timerRunning || timerCompleted || remainingSeconds != max(60, activity.durationMinutes * 60) {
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
                    resetTimer(for: activity)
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
            if !timerRunning && timerEndDate == nil {
                resetTimer(for: activity)
            } else {
                syncRemainingFromWallClock()
            }
        }
        .onDisappear {
            setIdleTimerDisabled(false)
        }
        .onChange(of: activity.id) { _, _ in
            resetTimer(for: activity)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                syncRemainingFromWallClock()
                if timerRunning {
                    setIdleTimerDisabled(true)
                }
            }
        }
        .onReceive(timer) { _ in
            syncRemainingFromWallClock()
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
