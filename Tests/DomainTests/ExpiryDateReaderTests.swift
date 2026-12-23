import Domain
import XCTest

final class ExpiryDateReaderTests: XCTestCase {
    private let now = date("2026-12-22 19:00")

    private func read(_ lines: String...) -> Date? {
        ExpiryDateReader.read(lines: lines, now: now, calendar: .seoul)
    }

    func testReadsCommonFormats() {
        XCTAssertEqual(read("소비기한 2027.01.15"), date("2027-01-15"))
        XCTAssertEqual(read("유통기한: 2027-1-5"), date("2027-01-05"))
        XCTAssertEqual(read("2027/01/15 까지"), date("2027-01-15"))
        XCTAssertEqual(read("2027년 1월 15일까지"), date("2027-01-15"))
        XCTAssertEqual(read("27.01.15"), date("2027-01-15"))
        XCTAssertEqual(read("EXP 20270115"), date("2027-01-15"))
        XCTAssertEqual(read("exp 270115"), date("2027-01-15"))
    }

    func testSkipsManufactureDate() {
        XCTAssertEqual(read("제조일자 2026.12.20 소비기한 2027.01.10"), date("2027-01-10"))
        XCTAssertEqual(read("소비기한 2027.01.10", "제조일 2026.12.20"), date("2027-01-10"))
        XCTAssertNil(read("제조일자 2026.12.20"))
    }

    func testKeywordOnPreviousLine() {
        XCTAssertEqual(read("제조일자", "2026.12.01", "소비기한", "2027.03.01"), date("2027-03-01"))
    }

    func testPrefersLaterDateWithoutKeyword() {
        XCTAssertEqual(read("2026.12.01", "2027.06.30"), date("2027-06-30"))
    }

    func testMonthDayNeedsKeywordAndPicksNearestYear() {
        XCTAssertEqual(read("1.5까지"), date("2027-01-05"))
        XCTAssertEqual(read("12.28 까지"), date("2026-12-28"))
        XCTAssertNil(read("1.5"))
    }

    func testIgnoresNoise() {
        XCTAssertNil(read("우유 900ML", "제품번호 123456789"))
        XCTAssertNil(read("2027.13.40"))
        XCTAssertNil(read("1999.01.01"))
        XCTAssertNil(read("2027.02.30"))
        XCTAssertNil(read())
    }
}
