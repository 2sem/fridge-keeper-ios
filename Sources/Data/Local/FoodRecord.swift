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
    /// 소비기한은 시각 없이 날짜(`yyyy-MM-dd`)로만 저장해요. 시간대가 바뀌어도 날짜가 밀리지 않아요.
    var expiryDay = ""
    var quantity = 1
    var memo = ""
    var addedAt = Date()
    var stateRaw = FoodItem.State.stored.rawValue
    var closedAt: Date?

    init(_ item: FoodItem, calendar: Calendar) {
        update(from: item, calendar: calendar)
    }

    func update(from item: FoodItem, calendar: Calendar) {
        id = item.id
        name = item.name
        categoryRaw = item.category.rawValue
        locationRaw = item.location.rawValue
        expiryDay = CalendarDay.string(from: item.expiryDate, calendar: calendar)
        quantity = item.quantity
        memo = item.memo
        addedAt = item.addedAt
        stateRaw = item.state.rawValue
        closedAt = item.closedAt
    }

    func item(calendar: Calendar) -> FoodItem {
        FoodItem(
            id: id,
            name: name,
            category: FoodCategory(rawValue: categoryRaw) ?? .other,
            location: StorageLocation(rawValue: locationRaw) ?? .fridge,
            expiryDate: CalendarDay.date(from: expiryDay, calendar: calendar) ?? calendar.startOfDay(for: addedAt),
            quantity: quantity,
            memo: memo,
            addedAt: addedAt,
            state: FoodItem.State(rawValue: stateRaw) ?? .stored,
            closedAt: closedAt
        )
    }
}

/// 날짜만 담는 문자열과 그 날 0시(지금 시간대) 사이 변환.
/// 문자열은 늘 양력으로 써서, 기기 달력을 불기·일본력으로 바꿔도 같은 날이에요.
enum CalendarDay {
    static func string(from date: Date, calendar: Calendar) -> String {
        let day = gregorian(calendar).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", day.year ?? 1, day.month ?? 1, day.day ?? 1)
    }

    static func date(from string: String, calendar: Calendar) -> Date? {
        let parts = string.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return gregorian(calendar).date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

    private static func gregorian(_ calendar: Calendar) -> Calendar {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        return gregorian
    }
}
