import Data
import Domain
import Foundation
import Presentation

/// Composition root: Data 구현을 Domain 유스케이스에 연결해 Presentation에 넘겨요.
@MainActor
enum AppContainer {
    static func makeAppViewModel() -> AppViewModel {
        let arguments = ProcessInfo.processInfo.arguments
        let isUITest = arguments.contains("-resetForUITests")
        let clock: () -> Date = { mockNow() ?? Date() }
        let defaults = UserDefaults.standard
        let settingsRepository = UserDefaultsReminderSettingsRepository(defaults: defaults)
        if isUITest {
            settingsRepository.reset()
            defaults.removeObject(forKey: "didAskReminders")
        }
        let repository: FoodRepository
        do {
            repository = try SwiftDataFoodRepository(inMemory: isUITest)
        } catch {
            // 저장소를 열 수 없으면 데이터는 잃지 않도록 손대지 않고 이번 실행만 메모리에서 동작해요.
            repository = try! SwiftDataFoodRepository(inMemory: true)
        }
        let fridge = FridgeUseCases(repository: repository, now: clock)
        #if DEBUG
        if arguments.contains("-seedDemo"), fridge.items().isEmpty {
            DemoData.items(now: clock()).forEach(fridge.save)
        }
        #endif
        return AppViewModel(
            fridge: fridge,
            settingsRepository: settingsRepository,
            reminderScheduler: LocalNotificationReminderScheduler(),
            defaults: defaults,
            now: clock
        )
    }

    /// Debug 전용: `-mockNow 2027-01-20`으로 실행하면 다른 날짜 기준으로 볼 수 있어요.
    private nonisolated static func mockNow() -> Date? {
        #if DEBUG
        guard let raw = UserDefaults.standard.string(forKey: "mockNow") else { return nil }
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: raw)
        #else
        return nil
        #endif
    }
}

#if DEBUG
/// 스크린샷·데모용 예시 식품. `-seedDemo`로 실행하면 냉장고가 비어 있을 때 채워요.
enum DemoData {
    static func items(now: Date) -> [FoodItem] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today) ?? today }
        return [
            FoodItem(name: "두부", category: .tofu, location: .fridge, expiryDate: day(-1), addedAt: day(-9)),
            FoodItem(name: "우유", category: .dairy, location: .fridge, expiryDate: day(0), memo: "1L", addedAt: day(-8)),
            FoodItem(name: "콩나물", category: .vegetable, location: .fridge, expiryDate: day(1), addedAt: day(-2)),
            FoodItem(name: "닭가슴살", category: .meat, location: .fridge, expiryDate: day(2), quantity: 3, addedAt: day(-1)),
            FoodItem(name: "요거트", category: .dairy, location: .fridge, expiryDate: day(3), quantity: 4, addedAt: day(-5)),
            FoodItem(name: "달걀", category: .egg, location: .fridge, expiryDate: day(12), quantity: 10, addedAt: day(-9)),
            FoodItem(name: "김치", category: .sideDish, location: .fridge, expiryDate: day(45), memo: "엄마 김치", addedAt: day(-15)),
            FoodItem(name: "냉동 만두", category: .readyMeal, location: .freezer, expiryDate: day(150), addedAt: day(-30)),
            FoodItem(name: "냉동 새우", category: .seafood, location: .freezer, expiryDate: day(60), addedAt: day(-20)),
            FoodItem(name: "식빵", category: .bread, location: .pantry, expiryDate: day(2), addedAt: day(-2)),
            FoodItem(name: "바나나", category: .fruit, location: .pantry, expiryDate: day(4), quantity: 5, addedAt: day(-1)),
            FoodItem(name: "상추", category: .vegetable, location: .fridge, expiryDate: day(-3), state: .discarded, closedAt: day(-2)),
            FoodItem(name: "사과", category: .fruit, location: .fridge, expiryDate: day(10), quantity: 2, state: .consumed, closedAt: day(-1)),
            FoodItem(name: "어묵", category: .seafood, location: .fridge, expiryDate: day(5), state: .consumed, closedAt: day(-4)),
        ]
    }
}
#endif
