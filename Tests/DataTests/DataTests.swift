import Data
import Domain
import XCTest

@MainActor
final class SwiftDataFoodRepositoryTests: XCTestCase {
    func testSaveUpdateDelete() throws {
        let repository = try SwiftDataFoodRepository(inMemory: true, calendar: { .seoul })
        var milk = FoodItem(name: "우유", category: .dairy, location: .fridge, expiryDate: try day(2027, 1, 15, in: .seoul), quantity: 2, memo: "1L")
        try repository.save(milk)
        XCTAssertEqual(try repository.all(), [milk])

        milk.state = .consumed
        milk.closedAt = Date(timeIntervalSince1970: 1_800_100_000)
        try repository.save(milk)
        XCTAssertEqual(try repository.all(), [milk])

        let tofu = FoodItem(name: "두부", category: .tofu, location: .fridge, expiryDate: try day(2027, 1, 20, in: .seoul))
        try repository.save(tofu)
        XCTAssertEqual(try repository.all().count, 2)

        try repository.delete(id: milk.id)
        XCTAssertEqual(try repository.all().map(\.name), ["두부"])
    }

    /// 서울에서 1월 15일로 넣은 식품은 뉴욕으로 가도 1월 15일이에요.
    func testExpiryDayKeepsDateAcrossTimeZones() throws {
        var current = Calendar.seoul
        let repository = try SwiftDataFoodRepository(inMemory: true, calendar: { current })
        try repository.save(FoodItem(name: "우유", expiryDate: try day(2027, 1, 15, in: .seoul).addingTimeInterval(9 * 3600)))
        current = .newYork
        let expiry = try XCTUnwrap(try repository.all().first?.expiryDate)
        let components = Calendar.newYork.dateComponents([.year, .month, .day, .hour], from: expiry)
        XCTAssertEqual(components, DateComponents(year: 2027, month: 1, day: 15, hour: 0))
    }

    /// 기기 달력을 불기로 바꿔도 소비기한은 같은 날이에요.
    func testExpiryDayKeepsDateAcrossCalendars() throws {
        var current = Calendar.seoul
        let repository = try SwiftDataFoodRepository(inMemory: true, calendar: { current })
        let expiry = try day(2027, 1, 15, in: .seoul)
        try repository.save(FoodItem(name: "우유", expiryDate: expiry))
        current = Calendar(identifier: .buddhist)
        current.timeZone = Calendar.seoul.timeZone
        XCTAssertEqual(try repository.all().first?.expiryDate, expiry)
    }

    private func day(_ year: Int, _ month: Int, _ day: Int, in calendar: Calendar) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: year, month: month, day: day)))
    }
}

private extension Calendar {
    static func gregorian(_ identifier: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: identifier)!
        return calendar
    }

    static let seoul = gregorian("Asia/Seoul")
    static let newYork = gregorian("America/New_York")
}

final class UserDefaultsReminderSettingsRepositoryTests: XCTestCase {
    func testRoundTripAndDefault() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "DataTests.\(UUID().uuidString)"))
        let repository = UserDefaultsReminderSettingsRepository(defaults: defaults)
        XCTAssertEqual(repository.load(), ReminderSettings())

        let settings = ReminderSettings(isEnabled: true, daysBefore: [7, 0], hour: 20, minute: 30, soonDays: 5)
        repository.save(settings)
        XCTAssertEqual(repository.load(), settings)
    }
}
