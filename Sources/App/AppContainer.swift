import Data
import Domain
import Foundation
import Presentation

/// Composition root: Data 구현을 Domain 유스케이스에 연결해 Presentation에 넘겨요.
@MainActor
enum AppContainer {
    /// 저장소를 열 수 없으면 `nil`. 임시 저장소로 바꾸면 입력한 식품이 앱을 끌 때 몰래 사라지기 때문이에요.
    static func makeAppViewModel() -> AppViewModel? {
        let arguments = ProcessInfo.processInfo.arguments
        let isUITest = arguments.contains("-resetForUITests")
        let clock: () -> Date = { mockNow() ?? Date() }
        let defaults = UserDefaults.standard
        let settingsRepository = UserDefaultsReminderSettingsRepository(defaults: defaults)
        if isUITest {
            settingsRepository.reset()
            defaults.removeObject(forKey: "didAskReminders")
        }
        guard let repository = try? SwiftDataFoodRepository(inMemory: isUITest) else { return nil }
        let fridge = FridgeUseCases(repository: repository, now: clock)
        #if DEBUG
        if arguments.contains("-seedDemo"), (try? fridge.items())?.isEmpty == true {
            DemoData.items(now: clock()).forEach { try? fridge.save($0) }
        }
        #endif
        return AppViewModel(
            fridge: fridge,
            settingsRepository: settingsRepository,
            reminderScheduler: LocalNotificationReminderScheduler(),
            textRecognizer: VisionPackageTextRecognizer(),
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
        // 냉장실은 지났어요·오늘까지 칸을 채우고, 나머지 칸은 옆으로 넘길 만큼 넣어요.
        return [
            FoodItem(name: "두부", category: .tofu, location: .fridge, expiryDate: day(-1), addedAt: day(-9)),
            FoodItem(name: "우유", category: .dairy, location: .fridge, expiryDate: day(0), memo: "1L", addedAt: day(-8)),
            FoodItem(name: "햄", category: .meat, location: .fridge, expiryDate: day(-2), addedAt: day(-10)),
            FoodItem(name: "생크림", category: .dairy, location: .fridge, expiryDate: day(-1), addedAt: day(-7)),
            FoodItem(name: "순두부", category: .tofu, location: .fridge, expiryDate: day(0), addedAt: day(-6)),
            FoodItem(name: "콩나물", category: .vegetable, location: .fridge, expiryDate: day(1), addedAt: day(-2)),
            FoodItem(name: "닭가슴살", category: .meat, location: .fridge, expiryDate: day(2), quantity: 3, addedAt: day(-1)),
            FoodItem(name: "요거트", category: .dairy, location: .fridge, expiryDate: day(3), quantity: 4, addedAt: day(-5)),
            FoodItem(name: "어묵", category: .seafood, location: .fridge, expiryDate: day(2), addedAt: day(-3)),
            FoodItem(name: "고추장 불고기", category: .readyMeal, location: .fridge, expiryDate: day(1), addedAt: day(-1)),
            FoodItem(name: "멸치볶음", category: .sideDish, location: .fridge, expiryDate: day(3), addedAt: day(-2)),
            FoodItem(name: "달걀", category: .egg, location: .fridge, expiryDate: day(12), quantity: 10, addedAt: day(-9)),
            FoodItem(name: "김치", category: .sideDish, location: .fridge, expiryDate: day(45), memo: "엄마 김치", addedAt: day(-15)),
            FoodItem(name: "버터", category: .dairy, location: .fridge, expiryDate: day(30), addedAt: day(-10)),
            FoodItem(name: "된장", category: .sauce, location: .fridge, expiryDate: day(120), addedAt: day(-40)),
            FoodItem(name: "오렌지 주스", category: .beverage, location: .fridge, expiryDate: day(9), addedAt: day(-2)),
            FoodItem(name: "치즈", category: .dairy, location: .fridge, expiryDate: day(20), quantity: 8, addedAt: day(-4)),
            FoodItem(name: "양파", category: .vegetable, location: .fridge, expiryDate: day(14), quantity: 3, addedAt: day(-3)),
            FoodItem(name: "당근", category: .vegetable, location: .fridge, expiryDate: day(10), quantity: 2, addedAt: day(-3)),
            FoodItem(name: "브로콜리", category: .vegetable, location: .fridge, expiryDate: day(5), addedAt: day(-1)),
            FoodItem(name: "딸기", category: .fruit, location: .fridge, expiryDate: day(4), addedAt: day(-1)),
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
