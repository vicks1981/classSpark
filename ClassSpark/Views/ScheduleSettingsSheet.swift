import SwiftUI

struct ScheduleSettingsSheet: View {
    @EnvironmentObject private var notifier: NotificationManager
    @EnvironmentObject private var store: PackStoreManager
    @Environment(\.dismiss) private var dismiss

    @State private var selectedAgeBands: Set<AgeBand> = AgeBand.defaultSelection
    @State private var startHour: Int = 8
    @State private var endHour: Int = 15
    @State private var dailyGoal: Int = 5
    @State private var selectedWeekdays: Set<Int> = Weekday.schoolDays
    @State private var showingLibrary = false
    @State private var showingStore = false
    @State private var showDiagnostics = false

    var body: some View {
        NavigationStack {
            Form {
                // Elementary Grade Levels (Multi-Select)
                Section {
                    ForEach(AgeBand.allCases) { band in
                        let isOn = selectedAgeBands.contains(band)
                        let isLastSelected = isOn && selectedAgeBands.count == 1
                        Button {
                            if isOn {
                                if selectedAgeBands.count > 1 {
                                    selectedAgeBands.remove(band)
                                }
                            } else {
                                selectedAgeBands.insert(band)
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: isOn ? "checkmark.square.fill" : "square")
                                    .font(.title3)
                                    .foregroundStyle(isOn ? band.color : .secondary)

                                Image(systemName: band.iconName)
                                    .foregroundStyle(band.color)
                                    .frame(width: 22)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(band.displayName)
                                        .foregroundStyle(.primary)
                                    Text(band.ageRangeLabel)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(isLastSelected)
                        .opacity(isLastSelected ? 0.6 : 1.0)
                    }
                } header: {
                    Text("Elementary Grade Levels")
                } footer: {
                    Text("Select one or more grade bands to tailor your starter sparks and store recommendations.")
                }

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

                // Activities Library & Spark Pack Store
                Section("Spark Packs & Activities") {
                    Button {
                        showingStore = true
                    } label: {
                        HStack {
                            Label("Spark Pack Store", systemImage: "bag.badge.plus")
                            Spacer()
                            Text("\(store.unlockedStorePacks.count)/\(StorePackCatalog.allPacks.count) unlocked")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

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

                    Button("Restore Previous Purchases") {
                        Task { await store.restorePurchases() }
                    }

                    #if DEBUG
                    Toggle("Debug: Unlock All Store Packs", isOn: $store.debugUnlockAllPacks)
                        .tint(.purple)
                    #endif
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
                    Link(destination: URL(string: "https://github.com/vicks1981/classSpark/blob/main/docs/privacy-policy.md")!) {
                        Label("Privacy Policy (100% On-Device)", systemImage: "hand.raised.fill")
                    }
                    Label("No Accounts, No Ads, No Student Data Collected", systemImage: "lock.shield")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Schedule & Settings")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                selectedAgeBands = notifier.selectedAgeBands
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
            .sheet(isPresented: $showingStore) {
                SparkStoreSheet()
            }
        }
    }

    private func applySettings() {
        notifier.updateSelectedAgeBands(selectedAgeBands)
        notifier.updateActiveHours(start: startHour, end: endHour)
        notifier.updateDailyGoal(dailyGoal)
        notifier.updateActiveWeekdays(selectedWeekdays)
    }
}
