import Foundation

/// 냉장고 식품 저장·정리.
@MainActor
public struct FridgeUseCases {
    private let repository: FoodRepository
    private let now: () -> Date

    public init(repository: FoodRepository, now: @escaping () -> Date = Date.init) {
        self.repository = repository
        self.now = now
    }

    public func items() throws -> [FoodItem] {
        try repository.all()
    }

    public func save(_ item: FoodItem) throws {
        var item = item
        item.name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
        item.quantity = max(1, item.quantity)
        try repository.save(item)
    }

    public func delete(_ item: FoodItem) throws {
        try repository.delete(id: item.id)
    }

    /// 다 먹음 또는 버림으로 정리해요.
    /// 저장된 원본의 상태만 바꿔서, 화면에서 고치다 만 내용은 저장하지 않아요.
    public func close(_ target: FoodItem, as state: FoodItem.State) throws {
        var item = try repository.all().first { $0.id == target.id } ?? target
        item.state = state
        item.closedAt = state == .stored ? nil : now()
        try repository.save(item)
    }

    /// 정리한 식품을 다시 냉장고로.
    public func restore(_ item: FoodItem) throws {
        try close(item, as: .stored)
    }
}

public enum FridgeSections {
    /// 보관 중인 식품을 상태별로 묶고, 각 묶음은 소비기한이 빠른 순으로 정렬해요.
    public static func make(
        items: [FoodItem],
        location: StorageLocation? = nil,
        query: String = "",
        soonDays: Int,
        now: Date,
        calendar: Calendar = .current
    ) -> [FridgeSection] {
        let query = query.trimmingCharacters(in: .whitespaces)
        let entries = items
            .filter { $0.isStored }
            .filter { location == nil || $0.location == location }
            .filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) || $0.memo.localizedCaseInsensitiveContains(query) }
            .map { FridgeSection.Entry(item: $0, daysLeft: Expiry.daysLeft(until: $0.expiryDate, now: now, calendar: calendar)) }
            .sorted { ($0.daysLeft, $0.item.name) < ($1.daysLeft, $1.item.name) }
        let grouped = Dictionary(grouping: entries) { Expiry.status(daysLeft: $0.daysLeft, soonDays: soonDays) }
        return ExpiryStatus.allCases.compactMap { status in
            guard let entries = grouped[status], !entries.isEmpty else { return nil }
            return FridgeSection(status: status, entries: entries)
        }
    }

    /// 최근 `days`일 동안 정리한 식품 통계.
    public static func stats(items: [FoodItem], days: Int = 30, now: Date, calendar: Calendar = .current) -> FoodStats {
        let since = calendar.date(byAdding: .day, value: -days, to: now) ?? now
        let recent = items.filter { ($0.closedAt ?? .distantPast) >= since }
        return FoodStats(
            consumed: recent.filter { $0.state == .consumed }.count,
            discarded: recent.filter { $0.state == .discarded }.count
        )
    }
}
