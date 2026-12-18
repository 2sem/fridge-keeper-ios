import Foundation

/// 냉장고에 넣어 둔 식품 하나.
public struct FoodItem: Identifiable, Codable, Hashable, Sendable {
    public enum State: String, Codable, Sendable {
        /// 아직 보관 중.
        case stored
        /// 다 먹음.
        case consumed
        /// 버림.
        case discarded
    }

    public var id: UUID
    public var name: String
    public var category: FoodCategory
    public var location: StorageLocation
    /// 포장에 적힌 소비기한(또는 유통기한) 날짜. 시각은 쓰지 않아요.
    public var expiryDate: Date
    public var quantity: Int
    public var memo: String
    public var addedAt: Date
    public var state: State
    /// 다 먹었거나 버린 시각.
    public var closedAt: Date?

    public init(
        id: UUID = UUID(),
        name: String,
        category: FoodCategory = .other,
        location: StorageLocation = .fridge,
        expiryDate: Date,
        quantity: Int = 1,
        memo: String = "",
        addedAt: Date = Date(),
        state: State = .stored,
        closedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.location = location
        self.expiryDate = expiryDate
        self.quantity = quantity
        self.memo = memo
        self.addedAt = addedAt
        self.state = state
        self.closedAt = closedAt
    }

    public var isStored: Bool { state == .stored }
}
