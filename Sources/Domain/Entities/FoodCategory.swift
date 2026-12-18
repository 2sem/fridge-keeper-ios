import Foundation

public enum FoodCategory: String, CaseIterable, Codable, Identifiable, Sendable {
    case vegetable
    case fruit
    case meat
    case seafood
    case dairy
    case egg
    case tofu
    case sideDish
    case readyMeal
    case bread
    case sauce
    case beverage
    case other

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .vegetable: "채소"
        case .fruit: "과일"
        case .meat: "육류"
        case .seafood: "수산물"
        case .dairy: "유제품"
        case .egg: "달걀"
        case .tofu: "두부·콩"
        case .sideDish: "반찬·김치"
        case .readyMeal: "간편식"
        case .bread: "빵·떡"
        case .sauce: "소스·양념"
        case .beverage: "음료"
        case .other: "기타"
        }
    }

    public var emoji: String {
        switch self {
        case .vegetable: "🥬"
        case .fruit: "🍎"
        case .meat: "🥩"
        case .seafood: "🐟"
        case .dairy: "🥛"
        case .egg: "🥚"
        case .tofu: "🧈"
        case .sideDish: "🥢"
        case .readyMeal: "🍱"
        case .bread: "🍞"
        case .sauce: "🧂"
        case .beverage: "🧃"
        case .other: "📦"
        }
    }
}
