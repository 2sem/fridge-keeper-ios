import Foundation

public enum ExpiryStatus: Int, CaseIterable, Comparable, Sendable {
    case expired
    case today
    case soon
    case fresh

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    public var title: String {
        switch self {
        case .expired: "기한이 지났어요"
        case .today: "오늘까지예요"
        case .soon: "곧 끝나요"
        case .fresh: "여유 있어요"
        }
    }
}

/// 날짜 단위(시각 무시)로 소비기한까지 남은 날을 계산해요.
public enum Expiry {
    /// 오늘이 소비기한이면 0, 지났으면 음수.
    public static func daysLeft(until expiryDate: Date, now: Date, calendar: Calendar = .current) -> Int {
        let today = calendar.startOfDay(for: now)
        let day = calendar.startOfDay(for: expiryDate)
        return calendar.dateComponents([.day], from: today, to: day).day ?? 0
    }

    /// - Parameter soonDays: 이 날 수 이내로 남으면 `.soon`.
    public static func status(daysLeft: Int, soonDays: Int) -> ExpiryStatus {
        if daysLeft < 0 { return .expired }
        if daysLeft == 0 { return .today }
        return daysLeft <= soonDays ? .soon : .fresh
    }

    public static func dDay(_ daysLeft: Int) -> String {
        if daysLeft == 0 { return "D-DAY" }
        return daysLeft > 0 ? "D-\(daysLeft)" : "D+\(-daysLeft)"
    }

    public static func phrase(_ daysLeft: Int) -> String {
        switch daysLeft {
        case ..<0: "\(-daysLeft)일 지남"
        case 0: "오늘까지"
        case 1: "내일까지"
        default: "\(daysLeft)일 남음"
        }
    }
}
