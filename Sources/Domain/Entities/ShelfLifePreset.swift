import Foundation

/// 자주 넣는 식품의 기본값. 포장에 적힌 날짜가 없을 때 소비기한을 추천하는 데만 써요.
public struct ShelfLifePreset: Identifiable, Equatable, Sendable {
    public var name: String
    public var category: FoodCategory
    public var location: StorageLocation
    /// 산 날부터 대략 며칠 안에 먹으면 되는지.
    public var days: Int

    public var id: String { name }

    public init(_ name: String, _ category: FoodCategory, _ location: StorageLocation, days: Int) {
        self.name = name
        self.category = category
        self.location = location
        self.days = days
    }

    public static let all: [ShelfLifePreset] = [
        .init("우유", .dairy, .fridge, days: 10),
        .init("요거트", .dairy, .fridge, days: 14),
        .init("치즈", .dairy, .fridge, days: 30),
        .init("버터", .dairy, .fridge, days: 60),
        .init("달걀", .egg, .fridge, days: 21),
        .init("계란", .egg, .fridge, days: 21),
        .init("두부", .tofu, .fridge, days: 10),
        .init("콩나물", .vegetable, .fridge, days: 3),
        .init("시금치", .vegetable, .fridge, days: 4),
        .init("상추", .vegetable, .fridge, days: 5),
        .init("대파", .vegetable, .fridge, days: 10),
        .init("양파", .vegetable, .pantry, days: 30),
        .init("감자", .vegetable, .pantry, days: 30),
        .init("당근", .vegetable, .fridge, days: 14),
        .init("오이", .vegetable, .fridge, days: 7),
        .init("애호박", .vegetable, .fridge, days: 7),
        .init("버섯", .vegetable, .fridge, days: 5),
        .init("사과", .fruit, .fridge, days: 30),
        .init("바나나", .fruit, .pantry, days: 5),
        .init("딸기", .fruit, .fridge, days: 3),
        .init("귤", .fruit, .pantry, days: 14),
        .init("돼지고기", .meat, .fridge, days: 3),
        .init("삼겹살", .meat, .fridge, days: 3),
        .init("소고기", .meat, .fridge, days: 4),
        .init("닭고기", .meat, .fridge, days: 2),
        .init("다진 고기", .meat, .fridge, days: 2),
        .init("냉동 고기", .meat, .freezer, days: 90),
        .init("햄", .meat, .fridge, days: 30),
        .init("생선", .seafood, .fridge, days: 2),
        .init("냉동 새우", .seafood, .freezer, days: 90),
        .init("어묵", .seafood, .fridge, days: 14),
        .init("김치", .sideDish, .fridge, days: 60),
        .init("반찬", .sideDish, .fridge, days: 4),
        .init("냉동 만두", .readyMeal, .freezer, days: 180),
        .init("냉동밥", .readyMeal, .freezer, days: 30),
        .init("식빵", .bread, .pantry, days: 4),
        .init("떡", .bread, .freezer, days: 60),
        .init("케첩", .sauce, .fridge, days: 180),
        .init("마요네즈", .sauce, .fridge, days: 90),
        .init("주스", .beverage, .fridge, days: 7),
    ]

    /// 이름에 `query`가 들어간 기본값. 앞부분이 맞는 것부터.
    public static func matching(_ query: String, limit: Int = 6) -> [ShelfLifePreset] {
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return [] }
        let hits = all.filter { $0.name.localizedCaseInsensitiveContains(query) || query.localizedCaseInsensitiveContains($0.name) }
        let prefix = hits.filter { $0.name.hasPrefix(query) }
        let rest = hits.filter { !$0.name.hasPrefix(query) }
        return Array((prefix + rest).prefix(limit))
    }

    public func expiryDate(from purchaseDate: Date, calendar: Calendar = .current) -> Date {
        let day = calendar.startOfDay(for: purchaseDate)
        return calendar.date(byAdding: .day, value: days, to: day) ?? day
    }
}
