import Foundation

/// 보관 중인 식품과 알림 설정으로 앞으로 보낼 알림을 만들어요.
/// 같은 날 알릴 식품은 알림 하나로 묶어요.
public enum ExpiryReminderPlanner {
    /// iOS는 앱마다 예약 알림을 64개까지만 보관해요.
    public static let maxReminders = 60

    public static func reminders(items: [FoodItem], settings: ReminderSettings, now: Date, calendar: Calendar = .current) -> [ExpiryReminder] {
        guard settings.isEnabled, !settings.daysBefore.isEmpty else { return [] }
        var byDay: [Date: [(item: FoodItem, daysLeft: Int)]] = [:]
        for item in items where item.isStored {
            let expiryDay = calendar.startOfDay(for: item.expiryDate)
            for daysBefore in settings.daysBefore where daysBefore >= 0 {
                guard let day = calendar.date(byAdding: .day, value: -daysBefore, to: expiryDay),
                      let fire = calendar.date(bySettingHour: settings.hour, minute: settings.minute, second: 0, of: day),
                      fire > now
                else { continue }
                byDay[day, default: []].append((item, daysBefore))
            }
        }
        return byDay.keys.sorted().prefix(maxReminders).map { day in
            let entries = byDay[day, default: []].sorted { ($0.daysLeft, $0.item.name) < ($1.daysLeft, $1.item.name) }
            var components = calendar.dateComponents([.year, .month, .day], from: day)
            components.hour = settings.hour
            components.minute = settings.minute
            return ExpiryReminder(
                id: idPrefix(components),
                date: components,
                title: title(entries.map(\.daysLeft)),
                body: body(entries),
                itemIDs: entries.map(\.item.id)
            )
        }
    }

    private static func idPrefix(_ c: DateComponents) -> String {
        String(format: "%@%04d-%02d-%02d", ExpiryReminder.idPrefix, c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func title(_ daysLeft: [Int]) -> String {
        let soonest = daysLeft.min() ?? 0
        switch soonest {
        case 0: return "오늘까지 먹어야 해요"
        case 1: return "내일까지 먹어야 해요"
        default: return "소비기한이 \(soonest)일 남았어요"
        }
    }

    static func body(_ entries: [(item: FoodItem, daysLeft: Int)]) -> String {
        let groups = Dictionary(grouping: entries, by: \.daysLeft).sorted { $0.key < $1.key }
        if groups.count == 1 { return names(entries.map(\.item.name)) }
        return groups.map { daysLeft, group in
            "\(Expiry.phrase(daysLeft)): \(names(group.map(\.item.name)))"
        }.joined(separator: " · ")
    }

    static func names(_ names: [String], limit: Int = 3) -> String {
        let shown = names.prefix(limit).joined(separator: ", ")
        return names.count > limit ? "\(shown) 외 \(names.count - limit)개" : shown
    }
}
