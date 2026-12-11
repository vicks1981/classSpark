import SwiftUI

struct ScheduleSettingsSheet: View {
    @EnvironmentObject private var notifier: NotificationManager
    @Environment(\.dismiss) private var dismiss

    @State private var startHour: Int = 8
    @State private var endHour: Int = 15
    @State private var dailyGoal: Int = 5
    @State private var selectedWeekdays: Set<Int> = Weekday.schoolDays
    @State private var showingLibrary = false
    @State private var showDiagnostics = false

    var body: some View {
        NavigationStack {
            Form {
                // Active School Hours & Days
                Section {
                    Picker("School Start", selection: $startHour) {
                        ForEach(6...16, id: \.self) { h in
                            Text(StreakCalculator.formatHourClock(h)).tag(h)
                        }
                    }
                    .onChange(of: startHour) { _, newStart in
                        if endHour < newStart { endHour = newStart }
                    }

                    Picker("School End", selection: $endHour) {
                        ForEach(startHour...20, id: \.self) { h in
                            Text(StreakCalculator.formatHourClock(h)).tag(h)
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("School Days")
                            .font(.subheadline)

                        HStack(spacing: 6) {
                            ForEach(Weekday.allCases) { day in
                                let isOn = selectedWeekdays.contains(day.rawValue)
                                Button {
                                    if isOn {
                                        if selectedWeekdays.count > 1 {
                                            selectedWeekdays.remove(day.rawValue)
                                        }
                                    } else {
                                        selectedWeekdays.insert(day.rawValue)
                                    }
                                } label: {
                                    Text(day.shortSymbol)
                                        .font(.caption.bold())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(isOn ? Color.teal : Color(.tertiarySystemFill))
                                        .foregroundStyle(isOn ? .white : .secondary)
                                        .clipShape(Circle())
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        HStack(spacing: 12) {
                            Button("School Week (Mon–Fri)") {
                                selectedWeekdays = Weekday.schoolDays
                            }
                            .font(.caption.weight(.semibold))
                            .buttonStyle(.bordered)

                            Button("Every Day") {
                                selectedWeekdays = Weekday.allDays
                            }
                            .font(.caption.weight(.semibold))
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding(.vertical, 4)

                    Toggle("No School / Pause Rest of Today", isOn: Binding(
                        get: { notifier.pauseRestOfToday },
                        set: { notifier.setPauseRestOfToday($0) }
                    ))
                } header: {
                    Text("School Schedule")
                } footer: {
                    Text("Prompts fire once per hour between :00 and :15 on active school days. Non-school days never break your class streak.")
                }

                // Daily Class Goal
                Section {
                    Stepper("Daily Class Goal: \(dailyGoal) sparks", value: $dailyGoal, in: 1...15)
                } header: {
                    Text("Daily Goal")
                } footer: {
                    Text("Great for celebrating when your class hits its daily teamwork & brain-break target.")
                }

                // Activities Library & Custom Sparks
                Section("Classroom Activities") {
                    Button {
                        showingLibrary = true
                    } label: {
                        HStack {
                            Label("Manage Activities & Custom Sparks", systemImage: "books.vertical.fill")
                            Spacer()
                            Text("\(notifier.customActivities.count) custom")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Notification & Watch Diagnostics
                Section("Diagnostics") {
                    DisclosureGroup("Notification & Watch Test", isExpanded: $showDiagnostics) {
                        Button {
                            notifier.sendFiveSecondTestPrompt()
                        } label: {
                            Label("Send 5-Second Test Alert (Lock Phone for Watch)", systemImage: "applewatch.radiowaves.left.and.right")
                        }

                        if let banner = notifier.testBannerMessage {
                            Text(banner)
                                .font(.caption)
                                .foregroundStyle(.green)
                        }

                        Button {
                            applySettings()
                            notifier.scheduleRollingPrompts(forceReschedule: true)
                            dismiss()
                        } label: {
                            Label("Reshuffle All Upcoming Prompts Now", systemImage: "arrow.triangle.2.circlepath")
                        }
                    }
                }

                Section("About ClassSpark") {
                    Label("100% On-Device — No Accounts, No Ads, No Tracking", systemImage: "hand.raised.fill")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Schedule & Settings")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                startHour = notifier.startHour
                endHour = notifier.endHour
                dailyGoal = notifier.dailyGoalActivities
                selectedWeekdays = notifier.activeWeekdays
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        applySettings()
                        dismiss()
                    }
                    .bold()
                }
            }
            .sheet(isPresented: $showingLibrary) {
                ActivityLibrarySheet()
            }
        }
    }

    private func applySettings() {
        notifier.updateActiveHours(start: startHour, end: endHour)
        notifier.updateDailyGoal(dailyGoal)
        notifier.updateActiveWeekdays(selectedWeekdays)
    }
}
