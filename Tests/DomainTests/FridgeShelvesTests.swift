import Domain
import XCTest

final class FridgeShelvesTests: XCTestCase {
    let now = date("2026-12-16 12:00")

    private var items: [FoodItem] {
        [
            FoodItem(name: "상추", category: .vegetable, expiryDate: date("2026-12-15")),
            FoodItem(name: "우유", category: .dairy, expiryDate: date("2026-12-16")),
            FoodItem(name: "사과", category: .fruit, expiryDate: date("2026-12-30")),
            FoodItem(name: "콩나물", category: .vegetable, expiryDate: date("2026-12-17")),
            FoodItem(name: "두부", category: .tofu, expiryDate: date("2026-12-18")),
            FoodItem(name: "김치", category: .sideDish, expiryDate: date("2027-02-01")),
            FoodItem(name: "냉동 새우", category: .seafood, location: .freezer, expiryDate: date("2027-03-01")),
        ]
    }

    func testCrisperKeepsOnlyFreshVegetables() {
        let shelves = FridgeShelves.make(items: items, location: .fridge, soonDays: 3, now: now, calendar: .seoul)
        XCTAssertEqual(shelves.map(\.kind), [.expired, .today, .soon, .fresh, .crisper])
        XCTAssertEqual(shelves[0].entries.map(\.item.name), ["상추"])
        XCTAssertEqual(shelves[1].entries.map(\.item.name), ["우유"])
        XCTAssertEqual(shelves[2].entries.map(\.item.name), ["콩나물", "두부"])
        XCTAssertEqual(shelves[3].entries.map(\.item.name), ["김치"])
        XCTAssertEqual(shelves[4].entries.map(\.item.name), ["사과"])
    }

    func testNoCrisperOutsideFridge() {
        let all = FridgeShelves.make(items: items, soonDays: 3, now: now, calendar: .seoul)
        XCTAssertFalse(all.contains { $0.kind == .crisper })
        XCTAssertEqual(all.first { $0.kind == .soon }?.entries.map(\.item.name), ["콩나물", "두부"])
        let freezer = FridgeShelves.make(items: items, location: .freezer, soonDays: 3, now: now, calendar: .seoul)
        XCTAssertEqual(freezer.map(\.kind), [.fresh])
    }

    func testEmptyShelvesAreOmitted() {
        XCTAssertEqual(FridgeShelves.make(items: [], location: .fridge, soonDays: 3, now: now, calendar: .seoul), [])
    }
}
