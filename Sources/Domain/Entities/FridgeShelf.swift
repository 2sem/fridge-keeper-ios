import Foundation

/// 냉장고 그림 화면의 한 칸. 위 칸일수록 급해요.
public struct FridgeShelf: Identifiable, Equatable, Sendable {
    public enum Kind: Int, CaseIterable, Sendable {
        case expired
        case today
        case soon
        case fresh
        /// 냉장실의 채소·과일 중 여유 있는 것. 곧 끝나는 건 위 칸에 둬서 놓치지 않게 해요.
        case crisper
    }

    public var kind: Kind
    public var entries: [FridgeSection.Entry]
    public var id: Int { kind.rawValue }
}

public enum FridgeShelves {
    /// 상태별 묶음을 냉장고 칸으로 나눠요. 채소칸은 냉장실을 볼 때만 따로 만들어요.
    public static func make(
        items: [FoodItem],
        location: StorageLocation? = nil,
        query: String = "",
        soonDays: Int,
        now: Date,
        calendar: Calendar = .current
    ) -> [FridgeShelf] {
        let sections = FridgeSections.make(
            items: items, location: location, query: query, soonDays: soonDays, now: now, calendar: calendar
        )
        var shelves: [FridgeShelf.Kind: [FridgeSection.Entry]] = [:]
        for section in sections {
            for entry in section.entries {
                shelves[kind(of: entry.item, status: section.status, location: location), default: []].append(entry)
            }
        }
        return FridgeShelf.Kind.allCases.compactMap { kind in
            guard let entries = shelves[kind], !entries.isEmpty else { return nil }
            return FridgeShelf(kind: kind, entries: entries.sorted { ($0.daysLeft, $0.item.name) < ($1.daysLeft, $1.item.name) })
        }
    }

    private static func kind(of item: FoodItem, status: ExpiryStatus, location: StorageLocation?) -> FridgeShelf.Kind {
        switch status {
        case .expired:
            return .expired
        case .today:
            return .today
        case .soon:
            return .soon
        case .fresh:
            if location == .fridge, item.category == .vegetable || item.category == .fruit { return .crisper }
            return .fresh
        }
    }
}
