import Domain
import XCTest

final class ShelfLifePresetTests: XCTestCase {
    func testMatchingPrefersPrefix() {
        XCTAssertEqual(ShelfLifePreset.matching("우").first?.name, "우유")
        XCTAssertEqual(ShelfLifePreset.matching("만두").map(\.name), ["냉동 만두"])
        XCTAssertEqual(ShelfLifePreset.matching("서울우유 1L").map(\.name), ["우유"])
        XCTAssertEqual(ShelfLifePreset.matching("계란 30구").map(\.name), ["계란"])
        XCTAssertEqual(ShelfLifePreset.matching("삼겹").first?.name, "삼겹살")
        XCTAssertTrue(ShelfLifePreset.matching("  ").isEmpty)
    }

    func testExpiryDateCountsFromPurchaseDay() {
        let milk = ShelfLifePreset.all.first { $0.name == "우유" }!
        XCTAssertEqual(milk.expiryDate(from: date("2026-12-16 21:00"), calendar: .seoul), date("2026-12-26"))
    }

    func testNamesAreUnique() {
        XCTAssertEqual(Set(ShelfLifePreset.all.map(\.name)).count, ShelfLifePreset.all.count)
    }
}
