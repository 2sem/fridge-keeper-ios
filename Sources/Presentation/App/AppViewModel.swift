import Domain
import Foundation
import Observation

@Observable
@MainActor
public final class AppViewModel {
    /// 보관 중인 것과 정리한 것을 모두 담아요.
    public private(set) var items: [FoodItem] = []
    /// 화면이 기준으로 삼는 지금 시각. 앱이 다시 열릴 때 갱신해요.
    public private(set) var now: Date
    public var settings: ReminderSettings {
        didSet {
            guard settings != oldValue else { return }
            settingsRepository.save(settings)
            rescheduleReminders()
        }
    }
    /// 알림 권한이 거부돼서 켜지 못했을 때.
    public private(set) var remindersDenied = false

    private let fridge: FridgeUseCases
    private let settingsRepository: ReminderSettingsRepository
    private let reminderScheduler: ReminderScheduler?
    private let defaults: UserDefaults
    private let clock: () -> Date
    private var reminderTask: Task<Void, Never>?
    private static let askedRemindersKey = "didAskReminders"

    public init(
        fridge: FridgeUseCases,
        settingsRepository: ReminderSettingsRepository,
        reminderScheduler: ReminderScheduler? = nil,
        defaults: UserDefaults = .standard,
        now: @escaping () -> Date = Date.init
    ) {
        self.fridge = fridge
        self.settingsRepository = settingsRepository
        self.reminderScheduler = reminderScheduler
        self.defaults = defaults
        self.clock = now
        self.now = now()
        self.settings = settingsRepository.load()
        self.items = fridge.items()
    }

    // MARK: - 목록

    public var storedItems: [FoodItem] { items.filter(\.isStored) }

    public func shelves(location: StorageLocation?, query: String) -> [FridgeShelf] {
        FridgeShelves.make(items: items, location: location, query: query, soonDays: settings.soonDays, now: now)
    }

    public func status(daysLeft: Int) -> ExpiryStatus {
        Expiry.status(daysLeft: daysLeft, soonDays: settings.soonDays)
    }

    public func daysLeft(_ item: FoodItem) -> Int {
        Expiry.daysLeft(until: item.expiryDate, now: now)
    }

    public func status(_ item: FoodItem) -> ExpiryStatus {
        Expiry.status(daysLeft: daysLeft(item), soonDays: settings.soonDays)
    }

    /// 상태별 개수(보관 중인 것만).
    public func count(_ status: ExpiryStatus) -> Int {
        storedItems.filter { self.status($0) == status }.count
    }

    public var history: [FoodItem] {
        items.filter { !$0.isStored }.sorted { ($0.closedAt ?? .distantPast) > ($1.closedAt ?? .distantPast) }
    }

    public var stats: FoodStats { FridgeSections.stats(items: items, now: now) }

    // MARK: - 편집

    public func newItem() -> FoodItem {
        let today = Calendar.current.startOfDay(for: now)
        return FoodItem(name: "", expiryDate: Calendar.current.date(byAdding: .day, value: 7, to: today) ?? today, addedAt: now)
    }

    public func save(_ item: FoodItem) {
        fridge.save(item)
        changed()
        askForRemindersOnce()
    }

    public func delete(_ item: FoodItem) {
        fridge.delete(item)
        changed()
    }

    public func consume(_ item: FoodItem) {
        fridge.close(item, as: .consumed)
        changed()
    }

    public func discard(_ item: FoodItem) {
        fridge.close(item, as: .discarded)
        changed()
    }

    public func restore(_ item: FoodItem) {
        fridge.restore(item)
        changed()
    }

    /// 앱이 다시 열렸을 때: 날짜가 바뀌었을 수 있어요.
    public func refresh() {
        now = clock()
        changed()
    }

    private func changed() {
        items = fridge.items()
        rescheduleReminders()
    }

    // MARK: - 알림

    public var canSchedule: Bool { reminderScheduler != nil }

    public func setRemindersEnabled(_ enabled: Bool) async {
        guard enabled else {
            settings.isEnabled = false
            return
        }
        let granted = await reminderScheduler?.requestAuthorization() ?? false
        remindersDenied = !granted
        settings.isEnabled = granted
    }

    /// 처음 식품을 넣을 때 한 번만 알림을 켤지 물어봐요.
    private func askForRemindersOnce() {
        guard reminderScheduler != nil, !defaults.bool(forKey: Self.askedRemindersKey) else { return }
        defaults.set(true, forKey: Self.askedRemindersKey)
        Task { await setRemindersEnabled(true) }
    }

    private func rescheduleReminders() {
        guard let reminderScheduler else { return }
        let reminders = ExpiryReminderPlanner.reminders(items: items, settings: settings, now: clock())
        reminderTask?.cancel()
        let previous = reminderTask
        reminderTask = Task {
            await previous?.value
            guard !Task.isCancelled else { return }
            await reminderScheduler.replace(with: reminders)
        }
    }
}
