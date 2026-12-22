import Domain
import XCTest

final class FridgeSectionsTests: XCTestCase {
    let now = date("2026-12-16 12:00")

    func testGroupsByStatusSortedByExpiry() {
        let items = [
            FoodItem(name: "김치", expiryDate: date("2027-02-01")),
            FoodItem(name: "우유", expiryDate: date("2026-12-18")),
            FoodItem(name: "두부", expiryDate: date("2026-12-16")),
            FoodItem(name: "상추", expiryDate: date("2026-12-14")),
            FoodItem(name: "콩나물", expiryDate: date("2026-12-17")),
            FoodItem(name: "요거트", expiryDate: date("2026-12-17"), state: .consumed),
        ]
        let sections = FridgeSections.make(items: items, soonDays: 3, now: now, calendar: .seoul)
        XCTAssertEqual(sections.map(\.status), [.expired, .today, .soon, .fresh])
        XCTAssertEqual(sections[2].entries.map(\.item.name), ["콩나물", "우유"])
        XCTAssertEqual(sections[2].entries.map(\.daysLeft), [1, 2])
    }

    func testFiltersByLocationAndQuery() {
        let items = [
            FoodItem(name: "냉동 만두", location: .freezer, expiryDate: date("2027-05-01")),
            FoodItem(name: "만두피", location: .fridge, expiryDate: date("2026-12-20")),
            FoodItem(name: "우유", location: .fridge, expiryDate: date("2026-12-20"), memo: "만두 반죽용"),
        ]
        let freezer = FridgeSections.make(items: items, location: .freezer, soonDays: 3, now: now, calendar: .seoul)
        XCTAssertEqual(freezer.flatMap(\.entries).map(\.item.name), ["냉동 만두"])
        let query = FridgeSections.make(items: items, location: .fridge, query: "만두", soonDays: 3, now: now, calendar: .seoul)
        XCTAssertEqual(query.flatMap(\.entries).map(\.item.name), ["만두피", "우유"])
    }

    func testStatsCountRecentClosedItems() {
        let items = [
            FoodItem(name: "a", expiryDate: now, state: .consumed, closedAt: date("2026-12-10")),
            FoodItem(name: "b", expiryDate: now, state: .consumed, closedAt: date("2026-12-01")),
            FoodItem(name: "c", expiryDate: now, state: .discarded, closedAt: date("2026-12-15")),
            FoodItem(name: "d", expiryDate: now, state: .discarded, closedAt: date("2026-10-01")),
            FoodItem(name: "e", expiryDate: now),
        ]
        let stats = FridgeSections.stats(items: items, now: now, calendar: .seoul)
        XCTAssertEqual(stats, FoodStats(consumed: 2, discarded: 1))
        XCTAssertEqual(stats.eatenRate!, 2.0 / 3.0, accuracy: 0.001)
    }
}
