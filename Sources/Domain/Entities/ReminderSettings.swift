import Foundation

/// 소비기한 알림 설정.
public struct ReminderSettings: Codable, Equatable, Sendable {
    /// 고를 수 있는 알림 시점(소비기한 며칠 전). 0은 당일.
    public static let availableDaysBefore = [7, 3, 1, 0]

    public var isEnabled: Bool
    public var daysBefore: Set<Int>
    public var hour: Int
    public var minute: Int
    /// 목록에서 "곧 끝나요"로 묶는 기준(남은 날 수).
    public var soonDays: Int

    public init(isEnabled: Bool = false, daysBefore: Set<Int> = [3, 1, 0], hour: Int = 9, minute: Int = 0, soonDays: Int = 3) {
        self.isEnabled = isEnabled
        self.daysBefore = daysBefore
        self.hour = hour
        self.minute = minute
        self.soonDays = soonDays
    }

    public static func label(daysBefore: Int) -> String {
        daysBefore == 0 ? "당일" : "\(daysBefore)일 전"
    }
}
