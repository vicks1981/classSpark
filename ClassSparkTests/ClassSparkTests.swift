import XCTest
import SwiftData
@testable import ClassSpark

final class ClassSparkTests: XCTestCase {
    private var fixedCalendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(secondsFromGMT: 0)!
        return cal
    }

    private func makeDate(year: Int, month: Int, day: Int, hour: Int = 9, minute: Int = 0) -> Date {
        let comps = DateComponents(year: year, month: month, day: day, hour: hour, minute: minute)
        return fixedCalendar.date(from: comps)!
    }

    // MARK: - StreakCalculator Tests

    func testActiveDayStreakPreservesSchoolStreakOverWeekend() {
        // 2026-12-07 is Monday; Friday Dec 4 & Thursday Dec 3 logged, Sat Dec 5 & Sun Dec 6 skipped
        let mondayMorning = makeDate(year: 2026, month: 12, day: 7, hour: 8)
        let timestamps = [
            makeDate(year: 2026, month: 12, day: 4, hour: 10), // Friday
            makeDate(year: 2026, month: 12, day: 3, hour: 11), // Thursday
            makeDate(year: 2026, month: 12, day: 2, hour: 14)  // Wednesday
        ]

        let streak = StreakCalculator.activeDayStreak(
            timestamps: timestamps,
            activeWeekdays: Weekday.schoolDays,
            referenceDate: mondayMorning,
            calendar: fixedCalendar
        )
        XCTAssertEqual(streak, 3)
    }

    func testActiveDayStreakCountsTodayAcrossWeekendToPreviousWeek() {
        // Monday Dec 7 logged + Friday Dec 4 logged -> 2-day school streak
        let mondayAfternoon = makeDate(year: 2026, month: 12, day: 7, hour: 14)
        let timestamps = [
            makeDate(year: 2026, month: 12, day: 7, hour: 9),
            makeDate(year: 2026, month: 12, day: 4, hour: 13)
        ]

        let streak = StreakCalculator.activeDayStreak(
            timestamps: timestamps,
            activeWeekdays: Weekday.schoolDays,
            referenceDate: mondayAfternoon,
            calendar: fixedCalendar
        )
        XCTAssertEqual(streak, 2)
    }

    func testActiveDayStreakResetsWhenSchoolDayMissed() {
        // Wednesday Dec 9 with Tuesday Dec 8 missed (only Monday Dec 7 logged)
        let wednesday = makeDate(year: 2026, month: 12, day: 9, hour: 12)
        let timestamps = [makeDate(year: 2026, month: 12, day: 7, hour: 10)]

        let streak = StreakCalculator.activeDayStreak(
            timestamps: timestamps,
            activeWeekdays: Weekday.schoolDays,
            referenceDate: wednesday,
            calendar: fixedCalendar
        )
        XCTAssertEqual(streak, 0)
    }

    func testFilterLogsAndCSVExport() {
        let now = makeDate(year: 2026, month: 12, day: 10, hour: 15)
        let todayLog = ActivityLog(activityTitle: "Compliment Spark", categoryKey: "teamwork", durationMinutes: 2, timestamp: makeDate(year: 2026, month: 12, day: 10, hour: 10))
        let weekLog = ActivityLog(activityTitle: "Animal Parade", categoryKey: "movement", durationMinutes: 2, timestamp: makeDate(year: 2026, month: 12, day: 5, hour: 10))
        let monthLog = ActivityLog(activityTitle: "Pass the Story", categoryKey: "creative", durationMinutes: 4, timestamp: makeDate(year: 2026, month: 11, day: 20, hour: 10))
        let oldLog = ActivityLog(activityTitle: "Freeze Statue", categoryKey: "movement", durationMinutes: 3, timestamp: makeDate(year: 2026, month: 10, day: 1, hour: 10))

        let all = [todayLog, weekLog, monthLog, oldLog]
        XCTAssertEqual(StreakCalculator.filterLogs(all, timeframe: .today, referenceDate: now, calendar: fixedCalendar).count, 1)
        XCTAssertEqual(StreakCalculator.filterLogs(all, timeframe: .week, referenceDate: now, calendar: fixedCalendar).count, 2)
        XCTAssertEqual(StreakCalculator.filterLogs(all, timeframe: .month, referenceDate: now, calendar: fixedCalendar).count, 3)

        let csv = StreakCalculator.generateCSV(logs: [todayLog, weekLog])
        XCTAssertTrue(csv.hasPrefix("timestamp,activity,category,duration_minutes\n"))
        XCTAssertTrue(csv.contains(",Compliment Spark,Teamwork & Kindness,2"))
        XCTAssertTrue(csv.contains(",Animal Parade,Movement & Brain Breaks,2"))
    }

    // MARK: - PromptSchedulerLogic Tests

    func testRollAgainExcludesCurrentActivityAndRespectsCategoryFilter() {
        let pool = ActivityCatalog.builtIn
        for _ in 0..<25 {
            let next = PromptSchedulerLogic.pickActivityForRollAgain(
                excluding: "Animal Parade",
                activePool: pool,
                preferredCategory: .movement
            )
            XCTAssertNotEqual(next.title, "Animal Parade")
            XCTAssertEqual(next.category, .movement)
        }
    }

    func testPlanRollingSlotsRespectsSchoolDaysPauseAndLoggedIDs() {
        // 2026-12-04 is Friday -> +1 Sat (skip), +2 Sun (skip), +3 Mon
        let fridayMorning = makeDate(year: 2026, month: 12, day: 4, hour: 7, minute: 30)
        let pool = Array(ActivityCatalog.builtIn.prefix(3))

        let slots = PromptSchedulerLogic.planRollingSlots(
            now: fridayMorning,
            dayCount: 4,
            startHour: 8,
            endHour: 10,
            activePool: pool,
            activeWeekdays: Weekday.schoolDays,
            pauseRestOfToday: false,
            existingIDs: ["spark-2026-12-4-8"],
            loggedIDs: ["spark-2026-12-4-9"],
            calendar: fixedCalendar,
            minuteProvider: { 5 },
            activityProvider: { $0[0] }
        )

        XCTAssertEqual(
            slots.map(\.identifier),
            [
                "spark-2026-12-4-10",
                "spark-2026-12-7-8",
                "spark-2026-12-7-9",
                "spark-2026-12-7-10"
            ]
        )
        // Consecutive slots should not repeat the same activity when 2+ are available
        for idx in 1..<slots.count {
            XCTAssertNotEqual(slots[idx].activity.title, slots[idx - 1].activity.title)
        }
    }

    func testPlanRollingSlotsSkipsTodayWhenPausedForNoSchool() {
        let mondayMorning = makeDate(year: 2026, month: 12, day: 7, hour: 7, minute: 30)
        let slots = PromptSchedulerLogic.planRollingSlots(
            now: mondayMorning,
            dayCount: 2,
            startHour: 8,
            endHour: 9,
            activePool: [ActivityCatalog.builtIn[0]],
            activeWeekdays: Weekday.schoolDays,
            pauseRestOfToday: true,
            existingIDs: [],
            loggedIDs: [],
            calendar: fixedCalendar,
            minuteProvider: { 10 },
            activityProvider: { $0[0] }
        )

        XCTAssertEqual(slots.map(\.identifier), ["spark-2026-12-8-8", "spark-2026-12-8-9"])
    }

    // MARK: - Catalog & SwiftData Persistence Tests

    func testActivityCatalogHasBalancedBuiltInCategoriesAndMergesCustomWithoutDuplicates() {
        XCTAssertEqual(ActivityCatalog.builtIn.count, 30)
        XCTAssertEqual(ActivityCatalog.activities(in: .teamwork).count, 10)
        XCTAssertEqual(ActivityCatalog.activities(in: .movement).count, 10)
        XCTAssertEqual(ActivityCatalog.activities(in: .creative).count, 10)

        let custom = [
            ClassroomActivity(title: "Sight Word Relay", category: .movement, durationMinutes: 4, instructions: "Relay to tap sight words!", isCustom: true),
            ClassroomActivity(title: "Compliment Spark", category: .teamwork, durationMinutes: 2, instructions: "Duplicate title", isCustom: true)
        ]

        let merged = ActivityCatalog.allActivities(customActivities: custom)
        XCTAssertEqual(merged.count, 31)
        XCTAssertNotNil(ActivityCatalog.activity(named: "Sight Word Relay", customActivities: custom))
    }

    @MainActor
    func testInMemorySwiftDataPersistence() throws {
        let container = SharedDatabase.makeContainer(inMemory: true)
        let context = container.mainContext

        context.insert(ActivityLog(activityTitle: "Compliment Spark", categoryKey: "teamwork", durationMinutes: 2))
        context.insert(ActivityLog(activityTitle: "Pass the Story", categoryKey: "creative", durationMinutes: 4))
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<ActivityLog>())
        XCTAssertEqual(fetched.count, 2)
        XCTAssertEqual(fetched.reduce(0) { $0 + $1.durationMinutes }, 6)
    }

    // MARK: - SparkPack Codec & Import Tests

    func testSparkPackDecodeEncodeRoundTripAndDeduplication() throws {
        let original = SparkPack(
            packId: "rainy-day-v1",
            name: "Rainy Day Recess",
            description: "Fun indoor activities",
            version: 1,
            activities: [
                SparkPackActivity(title: "Silent Ball", category: .teamwork, durationMinutes: 5, instructions: "Toss silently!"),
                SparkPackActivity(title: "Compliment Spark", category: .teamwork, durationMinutes: 2, instructions: "Built-in duplicate"),
                SparkPackActivity(title: "silent ball", category: .teamwork, durationMinutes: 4, instructions: "Intra-pack case duplicate")
            ]
        )

        let data = try SparkPackCodec.encode(original)
        let decoded = try SparkPackCodec.decode(from: data)
        XCTAssertEqual(decoded.packId, "rainy-day-v1")
        XCTAssertEqual(decoded.name, "Rainy Day Recess")
        XCTAssertEqual(decoded.activities.count, 3)

        let plan = SparkPackCodec.makeImportPlan(pack: decoded, existingActivities: ActivityCatalog.builtIn)
        XCTAssertEqual(plan.addedCount, 1)
        XCTAssertEqual(plan.duplicateCount, 2)
        XCTAssertEqual(plan.newActivities.first?.title, "Silent Ball")
        XCTAssertEqual(plan.newActivities.first?.packId, "rainy-day-v1")
        XCTAssertEqual(plan.newActivities.first?.packName, "Rainy Day Recess")
        XCTAssertTrue(plan.newActivities.first?.isCustom ?? false)
    }

    func testSparkPackDecodesBareActivityArrayAndRejectsInvalidJSON() throws {
        let bareJSON = """
        [
          {
            "title": "Popcorn Spelling",
            "category": "movement",
            "durationMinutes": 3,
            "instructions": "Jump on each letter!"
          }
        ]
        """.data(using: .utf8)!

        let pack = try SparkPackCodec.decode(from: bareJSON, fallbackName: "Phonics Quick Pack")
        XCTAssertEqual(pack.name, "Phonics Quick Pack")
        XCTAssertEqual(pack.activities.count, 1)
        XCTAssertEqual(pack.activities[0].title, "Popcorn Spelling")

        let badJSON = "not valid json".data(using: .utf8)!
        XCTAssertThrowsError(try SparkPackCodec.decode(from: badJSON)) { error in
            XCTAssertEqual(error as? SparkPackError, .invalidFormat)
        }
    }

    func testSparkPackSafeFilenameSanitizesSpecialCharacters() {
        XCTAssertEqual(
            SparkPackCodec.safeFilename(for: "Sight Words & Phonics Fun!"),
            "Sight-Words-Phonics-Fun.classspark"
        )
    }

    // MARK: - Elementary Multi-Grade & StoreKit Entitlement Tests

    func testElementaryStarterCatalogsAreBalancedAcrossAllThreeGradeBands() {
        XCTAssertEqual(ActivityCatalog.earlyChildhoodBuiltIn.count, 24)
        XCTAssertEqual(ActivityCatalog.builtIn.count, 30)
        XCTAssertEqual(ActivityCatalog.upperElementaryBuiltIn.count, 24)
        XCTAssertEqual(ActivityCatalog.allBuiltIn.count, 78)

        for band in AgeBand.allCases {
            let bandSparks = ActivityCatalog.builtIn(for: [band])
            XCTAssertGreaterThanOrEqual(bandSparks.count, 24)
            for category in ActivityCategory.allCases {
                let count = bandSparks.filter { $0.category == category }.count
                XCTAssertGreaterThanOrEqual(count, 8, "Expected >=8 sparks for \(band) / \(category)")
            }
        }

        // Multi-select combines selected bands cleanly
        let combined = ActivityCatalog.builtIn(for: [.earlyChildhood, .upperElementary])
        XCTAssertEqual(combined.count, 48)
    }

    func testStoreCatalogBundlesUnlockOnlyTheirGradeBandPacks() {
        let g12Bundle = StorePackCatalog.bundle(for: .earlyElementary)!
        let unlocked = PackEntitlementResolver.unlockedPacks(purchasedProductIDs: [g12Bundle.productID])
        XCTAssertEqual(unlocked.count, 4)
        XCTAssertTrue(unlocked.allSatisfy { $0.primaryAgeBand == .earlyElementary })
        XCTAssertTrue(PackEntitlementResolver.isBundleUnlocked(bundle: g12Bundle, purchasedProductIDs: [g12Bundle.productID]))

        let preKBundle = StorePackCatalog.bundle(for: .earlyChildhood)!
        XCTAssertFalse(PackEntitlementResolver.isBundleUnlocked(bundle: preKBundle, purchasedProductIDs: [g12Bundle.productID]))
    }

    func testOwningAllIndividualPacksMarksGradeBundleUnlocked() {
        let preKBundle = StorePackCatalog.bundle(for: .earlyChildhood)!
        let individualIDs = Set(preKBundle.includedPackProductIDs)
        XCTAssertTrue(PackEntitlementResolver.isBundleUnlocked(bundle: preKBundle, purchasedProductIDs: individualIDs))

        let seasonalPack = StorePackCatalog.allPacks.first { $0.productID == StorePackCatalog.packSeasonalWinter }!
        XCTAssertTrue(seasonalPack.matches(ageBands: [.earlyChildhood]))
        XCTAssertTrue(seasonalPack.matches(ageBands: [.earlyElementary]))
        XCTAssertTrue(seasonalPack.matches(ageBands: [.upperElementary]))
    }

    func testExportPackExcludesPurchasedStoreActivities() {
        let paidActivity = StorePackCatalog.allPacks[0].activities[0]
        XCTAssertTrue(paidActivity.isPurchasedStoreActivity)

        let userCustom = ClassroomActivity(
            title: "My Custom Relay",
            category: .movement,
            durationMinutes: 3,
            instructions: "Run around desks safely!",
            isCustom: true
        )
        XCTAssertFalse(userCustom.isPurchasedStoreActivity)

        let exportPack = SparkPackCodec.makeExportPack(
            name: "Mixed Export",
            activities: [paidActivity, userCustom]
        )
        XCTAssertEqual(exportPack.activities.count, 1)
        XCTAssertEqual(exportPack.activities.first?.title, "My Custom Relay")
    }
}
