import Foundation

/// 목록 화면의 상태별 묶음.
public struct FridgeSection: Identifiable, Equatable, Sendable {
    public struct Entry: Identifiable, Equatable, Sendable {
        public var item: FoodItem
        public var daysLeft: Int
        public var id: UUID { item.id }
    }

    public var status: ExpiryStatus
    public var entries: [Entry]
    public var id: Int { status.rawValue }
}

/// 다 먹은 것과 버린 것의 기록.
public struct FoodStats: Equatable, Sendable {
    public var consumed: Int
    public var discarded: Int

    public init(consumed: Int, discarded: Int) {
        self.consumed = consumed
        self.discarded = discarded
    }

    public var total: Int { consumed + discarded }
    /// 끝난 식품 중 다 먹은 비율(0...1). 기록이 없으면 nil.
    public var eatenRate: Double? { total == 0 ? nil : Double(consumed) / Double(total) }
}
