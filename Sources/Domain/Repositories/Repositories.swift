import Foundation

@MainActor
public protocol FoodRepository: AnyObject {
    func all() throws -> [FoodItem]
    /// 같은 `id`가 있으면 고치고, 없으면 새로 넣어요.
    func save(_ item: FoodItem) throws
    func delete(id: UUID) throws
}

public protocol ReminderSettingsRepository: Sendable {
    func load() -> ReminderSettings
    func save(_ settings: ReminderSettings)
}

public protocol ReminderScheduler: Sendable {
    /// 필요하면 알림 권한을 요청해요. 알림을 보여줄 수 있으면 `true`.
    func requestAuthorization() async -> Bool
    /// 예약된 소비기한 알림을 모두 이것으로 바꿔요(빈 배열이면 모두 취소).
    func replace(with reminders: [ExpiryReminder]) async
}

public protocol PackageTextRecognizer: Sendable {
    /// 사진 속 글자를 줄 단위로 읽어요. 읽은 글자가 없으면 빈 배열.
    func lines(in imageData: Data) async throws -> [String]
}
