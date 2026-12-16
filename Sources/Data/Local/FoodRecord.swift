import Domain
import Foundation
import SwiftData

/// SwiftData 저장 형태. 나중에 iCloud(CloudKit) 동기화를 붙일 수 있게 모든 속성에 기본값을 두고 unique 제약은 쓰지 않아요.
@Model
final class FoodRecord {
    var id = UUID()
    var name = ""
    var categoryRaw = FoodCategory.other.rawValue
    var locationRaw = StorageLocation.fridge.rawValue
    var expiryDate = Date()
    var quantity = 1
    var memo = ""
    var addedAt = Date()
    var stateRaw = FoodItem.State.stored.rawValue
    var closedAt: Date?

    init(_ item: FoodItem) {
        update(from: item)
    }

    func update(from item: FoodItem) {
        id = item.id
        name = item.name
        categoryRaw = item.category.rawValue
        locationRaw = item.location.rawValue
        expiryDate = item.expiryDate
        quantity = item.quantity
        memo = item.memo
        addedAt = item.addedAt
        stateRaw = item.state.rawValue
        closedAt = item.closedAt
    }

    var item: FoodItem {
        FoodItem(
            id: id,
            name: name,
            category: FoodCategory(rawValue: categoryRaw) ?? .other,
            location: StorageLocation(rawValue: locationRaw) ?? .fridge,
            expiryDate: expiryDate,
            quantity: quantity,
            memo: memo,
            addedAt: addedAt,
            state: FoodItem.State(rawValue: stateRaw) ?? .stored,
            closedAt: closedAt
        )
    }
}
