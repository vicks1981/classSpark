import SwiftUI

struct OnboardingView: View {
    @ObservedObject var notifier: NotificationManager
    @State private var currentPage = 0
    @State private var selectedAgeBands: Set<AgeBand> = AgeBand.defaultSelection
    @State private var startHour = 8
    @State private var endHour = 15
    @State private var selectedWeekdays: Set<Int> = Weekday.schoolDays

    private let lastPageIndex = 3

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                // Page 1: Value proposition for Elementary classrooms
                VStack(spacing: 24) {
                    Spacer()
                    Image(systemName: "sparkles")
                        .font(.system(size: 62))
                        .foregroundStyle(.teal.gradient)
                        .padding(24)
                        .background(Color.teal.opacity(0.14))
                        .clipShape(Circle())

                    VStack(spacing: 10) {
                        Text("Fun Sparks for Your Classroom")
                            .font(.title.bold())
                            .multilineTextAlignment(.center)
                        Text("Bring quick 2–5 minute teamwork, movement, and creative prompts into your elementary school day—with zero prep.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 28)

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Read-aloud prompts + built-in class timer", systemImage: "timer")
                        Label("Tap Done or Roll Again on iPhone or Apple Watch", systemImage: "applewatch")
                        Label("100% private — stays on your device, no accounts", systemImage: "lock.shield")
                    }
                    .font(.subheadline)
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 24)

                    Spacer()
                }
                .tag(0)

                // Page 2: Choose Elementary Grade Band(s)
                VStack(spacing: 18) {
                    Spacer()
                    Text("Who Are You Teaching?")
                        .font(.title2.bold())
                    Text("Pick one or more Elementary grade levels—specials teachers can select all that apply! You can change this anytime.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    VStack(spacing: 10) {
                        ForEach(AgeBand.allCases) { band in
                            let isSelected = selectedAgeBands.contains(band)
                            Button {
                                if isSelected {
                                    if selectedAgeBands.count > 1 {
                                        selectedAgeBands.remove(band)
                                    }
                                } else {
                                    selectedAgeBands.insert(band)
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: band.iconName)
                                        .font(.title3)
                                        .foregroundStyle(band.color)
                                        .frame(width: 38, height: 38)
                                        .background(band.color.opacity(0.14))
                                        .clipShape(RoundedRectangle(cornerRadius: 10))

                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(spacing: 6) {
                                            Text(band.displayName)
                                                .font(.subheadline.bold())
                                                .foregroundStyle(.primary)
                                            Text(band.ageRangeLabel)
                                                .font(.caption2.weight(.semibold))
                                                .foregroundStyle(.secondary)
                                        }
                                        Text(band.subtitle)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .multilineTextAlignment(.leading)
                                    }

                                    Spacer()

                                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                        .font(.title3)
                                        .foregroundStyle(isSelected ? band.color : .secondary)
                                }
                                .padding(12)
                                .background(Color(.secondarySystemGroupedBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .strokeBorder(isSelected ? band.color.opacity(0.6) : Color.clear, lineWidth: 1.5)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                }
                .tag(1)

                // Page 3: School hours & weekdays
                VStack(spacing: 20) {
                    Spacer()
                    Text("Set Your School Day")
                        .font(.title2.bold())
                    Text("Prompts fire once per hour between :00 and :15 during your school hours—and pause automatically on weekends.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    VStack(spacing: 14) {
                        HStack {
                            Text("Start")
                                .font(.headline)
                            Spacer()
                            Picker("Start", selection: $startHour) {
                                ForEach(6...16, id: \.self) { h in
                                    Text(StreakCalculator.formatHourClock(h)).tag(h)
                                }
                            }
                            .onChange(of: startHour) { _, newStart in
                                if endHour < newStart { endHour = newStart }
                            }
                        }

                        Divider()

                        HStack {
                            Text("End")
                                .font(.headline)
                            Spacer()
                            Picker("End", selection: $endHour) {
                                ForEach(startHour...20, id: \.self) { h in
                                    Text(StreakCalculator.formatHourClock(h)).tag(h)
                                }
                            }
                        }

                        Divider()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("School Days")
                                .font(.subheadline.weight(.semibold))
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
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal, 24)

                    Spacer()
                }
                .tag(2)

                // Page 4: Notification permission
                VStack(spacing: 24) {
                    Spacer()
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.orange.gradient)
                        .padding(24)
                        .background(Color.orange.opacity(0.14))
                        .clipShape(Circle())

                    VStack(spacing: 10) {
                        Text("Allow School-Day Prompts")
                            .font(.title.bold())
                        Text("ClassSpark uses local notifications so you can glance at an activity, tap Roll Again for a fresh idea, or tap Done right from your Lock Screen or Apple Watch.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 28)

                    Spacer()
                }
                .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Button {
                if currentPage < lastPageIndex {
                    withAnimation {
                        currentPage += 1
                    }
                } else {
                    notifier.updateSelectedAgeBands(selectedAgeBands)
                    notifier.updateActiveHours(start: startHour, end: endHour)
                    notifier.updateActiveWeekdays(selectedWeekdays)
                    notifier.completeOnboarding()
                }
            } label: {
                Text(currentPage < lastPageIndex ? "Continue" : "Enable Notifications & Start")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .tint(.teal)
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
        .onAppear {
            selectedAgeBands = notifier.selectedAgeBands
            startHour = notifier.startHour
            endHour = notifier.endHour
            selectedWeekdays = notifier.activeWeekdays
        }
    }
}
