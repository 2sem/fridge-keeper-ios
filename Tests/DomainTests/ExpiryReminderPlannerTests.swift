import Domain
import XCTest

final class ExpiryReminderPlannerTests: XCTestCase {
    let settings = ReminderSettings(isEnabled: true, daysBefore: [3, 1, 0], hour: 9, minute: 0)

    func item(_ name: String, _ expiry: String, state: FoodItem.State = .stored) -> FoodItem {
        FoodItem(name: name, expiryDate: date(expiry), state: state)
    }

    func plan(_ items: [FoodItem], now: String = "2026-12-16 08:00", settings: ReminderSettings? = nil) -> [ExpiryReminder] {
        ExpiryReminderPlanner.reminders(items: items, settings: settings ?? self.settings, now: date(now), calendar: .seoul)
    }

    func testOneReminderPerChosenDay() {
        let reminders = plan([item("우유", "2026-12-20")])
        XCTAssertEqual(reminders.map(\.id), ["expiry.2026-12-17", "expiry.2026-12-19", "expiry.2026-12-20"])
        XCTAssertEqual(reminders.map(\.title), ["소비기한이 3일 남았어요", "내일까지 먹어야 해요", "오늘까지 먹어야 해요"])
        XCTAssertEqual(reminders[0].body, "우유")
        XCTAssertEqual(reminders[0].date, DateComponents(year: 2026, month: 12, day: 17, hour: 9, minute: 0))
    }

    func testSkipsPastTimesAndClosedItems() {
        let reminders = plan(
            [item("두부", "2026-12-16"), item("달걀", "2026-12-17"), item("요거트", "2026-12-17", state: .consumed)],
            now: "2026-12-16 10:00"
        )
        // 오늘 9시는 지났고, 달걀은 내일 당일 알림만 남아요.
        XCTAssertEqual(reminders.map(\.id), ["expiry.2026-12-17"])
        XCTAssertEqual(reminders[0].title, "오늘까지 먹어야 해요")
        XCTAssertEqual(reminders[0].body, "달걀")
    }

    func testGroupsItemsOnSameDay() {
        let reminders = plan([
            item("우유", "2026-12-18"),
            item("두부", "2026-12-18"),
            item("상추", "2026-12-18"),
            item("콩나물", "2026-12-18"),
            item("햄", "2026-12-21"),
        ])
        let dec18 = reminders.first { $0.id == "expiry.2026-12-18" }!
        XCTAssertEqual(dec18.title, "오늘까지 먹어야 해요")
        XCTAssertEqual(dec18.body, "오늘까지: 두부, 상추, 우유 외 1개 · 3일 남음: 햄")
        XCTAssertEqual(dec18.itemIDs.count, 5)
    }

    func testDisabledOrNoDaysMakesNothing() {
        var off = settings
        off.isEnabled = false
        XCTAssertTrue(plan([item("우유", "2026-12-20")], settings: off).isEmpty)
        var none = settings
        none.daysBefore = []
        XCTAssertTrue(plan([item("우유", "2026-12-20")], settings: none).isEmpty)
    }

    func testCapsAtMaxReminders() {
        let items = (1...100).map { item("식품\($0)", "2027-01-01") }
            + (1...100).map { day in FoodItem(name: "일\(day)", expiryDate: Calendar.seoul.date(byAdding: .day, value: day, to: date("2026-12-17"))!) }
        let reminders = plan(items)
        XCTAssertEqual(reminders.count, ExpiryReminderPlanner.maxReminders)
        XCTAssertEqual(reminders.first?.id, "expiry.2026-12-16")
    }
}
