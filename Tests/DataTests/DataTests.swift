import Data
import Domain
import XCTest

@MainActor
final class SwiftDataFoodRepositoryTests: XCTestCase {
    func testSaveUpdateDelete() throws {
        let repository = try SwiftDataFoodRepository(inMemory: true)
        var milk = FoodItem(name: "우유", category: .dairy, location: .fridge, expiryDate: Date(timeIntervalSince1970: 1_800_000_000), quantity: 2, memo: "1L")
        try repository.save(milk)
        XCTAssertEqual(try repository.all(), [milk])

        milk.state = .consumed
        milk.closedAt = Date(timeIntervalSince1970: 1_800_100_000)
        try repository.save(milk)
        XCTAssertEqual(try repository.all(), [milk])

        let tofu = FoodItem(name: "두부", category: .tofu, location: .fridge, expiryDate: Date())
        try repository.save(tofu)
        XCTAssertEqual(try repository.all().count, 2)

        try repository.delete(id: milk.id)
        XCTAssertEqual(try repository.all().map(\.name), ["두부"])
    }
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
