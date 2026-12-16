import Domain
import XCTest

final class ExpiryTests: XCTestCase {
    func testDaysLeftIgnoresTimeOfDay() {
        let now = date("2026-12-16 23:50")
        XCTAssertEqual(Expiry.daysLeft(until: date("2026-12-16"), now: now, calendar: .seoul), 0)
        XCTAssertEqual(Expiry.daysLeft(until: date("2026-12-17 00:10"), now: now, calendar: .seoul), 1)
        XCTAssertEqual(Expiry.daysLeft(until: date("2026-12-14"), now: now, calendar: .seoul), -2)
        XCTAssertEqual(Expiry.daysLeft(until: date("2027-01-15"), now: now, calendar: .seoul), 30)
    }

    func testStatus() {
        XCTAssertEqual(Expiry.status(daysLeft: -1, soonDays: 3), .expired)
        XCTAssertEqual(Expiry.status(daysLeft: 0, soonDays: 3), .today)
        XCTAssertEqual(Expiry.status(daysLeft: 3, soonDays: 3), .soon)
        XCTAssertEqual(Expiry.status(daysLeft: 4, soonDays: 3), .fresh)
    }

    func testLabels() {
        XCTAssertEqual(Expiry.dDay(3), "D-3")
        XCTAssertEqual(Expiry.dDay(0), "D-DAY")
        XCTAssertEqual(Expiry.dDay(-2), "D+2")
        XCTAssertEqual(Expiry.phrase(-2), "2일 지남")
        XCTAssertEqual(Expiry.phrase(0), "오늘까지")
        XCTAssertEqual(Expiry.phrase(1), "내일까지")
        XCTAssertEqual(Expiry.phrase(5), "5일 남음")
    }
}
