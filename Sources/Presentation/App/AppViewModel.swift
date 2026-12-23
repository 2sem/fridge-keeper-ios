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
    /// 저장소를 읽거나 쓰지 못했을 때 보여줄 문구.
    public var errorMessage: String?
    /// 방금 다 먹음·버림으로 정리한 식품. 잠깐 되돌리기를 보여 줘요.
    public private(set) var recentlyClosed: FoodItem?

    private let fridge: FridgeUseCases
    private let settingsRepository: ReminderSettingsRepository
    private let reminderScheduler: ReminderScheduler?
    private let textRecognizer: PackageTextRecognizer?
    private let defaults: UserDefaults
    private let clock: () -> Date
    private var reminderTask: Task<Void, Never>?
    private static let askedRemindersKey = "didAskReminders"

    public init(
        fridge: FridgeUseCases,
        settingsRepository: ReminderSettingsRepository,
        reminderScheduler: ReminderScheduler? = nil,
        textRecognizer: PackageTextRecognizer? = nil,
        defaults: UserDefaults = .standard,
        now: @escaping () -> Date = Date.init
    ) {
        self.fridge = fridge
        self.settingsRepository = settingsRepository
        self.reminderScheduler = reminderScheduler
        self.textRecognizer = textRecognizer
        self.defaults = defaults
        self.clock = now
        self.now = now()
        self.settings = settingsRepository.load()
        reload()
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

    /// 이 칸에 지났거나 오늘까지인 식품이 있는지.
    public func hasUrgent(in location: StorageLocation) -> Bool {
        storedItems.contains { $0.location == location && [.expired, .today].contains(status($0)) }
    }

    /// 이 상태의 식품이 가장 급하게 들어 있는 칸.
    public func location(of statuses: Set<ExpiryStatus>) -> StorageLocation? {
        storedItems
            .filter { statuses.contains(status($0)) }
            .min { daysLeft($0) < daysLeft($1) }?
            .location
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

    public var canReadPackage: Bool { textRecognizer != nil }

    /// 포장지 사진에서 소비기한을 읽어요. 날짜를 찾지 못하면 `nil`.
    public func readExpiryDate(from imageData: Data) async -> Date? {
        guard let textRecognizer, let lines = try? await textRecognizer.lines(in: imageData) else { return nil }
        return ExpiryDateReader.read(lines: lines, now: now)
    }

    // 성공하면 `true`. 실패하면 `errorMessage`를 채우고 화면은 그대로 둬요.

    @discardableResult
    public func save(_ item: FoodItem) -> Bool {
        let saved = perform { try fridge.save(item) }
        if saved { askForRemindersOnce() }
        return saved
    }

    @discardableResult
    public func delete(_ item: FoodItem) -> Bool {
        let deleted = perform { try fridge.delete(item) }
        if deleted, recentlyClosed?.id == item.id { recentlyClosed = nil }
        return deleted
    }

    @discardableResult
    public func consume(_ item: FoodItem) -> Bool {
        close(item, as: .consumed)
    }

    @discardableResult
    public func discard(_ item: FoodItem) -> Bool {
        close(item, as: .discarded)
    }

    public func undoClose() {
        guard let item = recentlyClosed else { return }
        recentlyClosed = nil
        restore(item)
    }

    public func dismissUndo() {
        recentlyClosed = nil
    }

    private func close(_ item: FoodItem, as state: FoodItem.State) -> Bool {
        let closed = perform { try fridge.close(item, as: state) }
        if closed { recentlyClosed = items.first { $0.id == item.id } }
        return closed
    }

    @discardableResult
    public func restore(_ item: FoodItem) -> Bool {
        perform { try fridge.restore(item) }
    }

    /// 앱이 다시 열렸을 때: 날짜나 시간대가 바뀌었을 수 있어요.
    public func refresh() {
        now = clock()
        changed()
    }

    private func perform(_ write: () throws -> Void) -> Bool {
        do {
            try write()
        } catch {
            errorMessage = "저장하지 못했어요. 기기 저장 공간을 확인하고 다시 시도해 주세요."
            changed()
            return false
        }
        changed()
        return true
    }

    private func changed() {
        reload()
        rescheduleReminders()
    }

    private func reload() {
        do {
            items = try fridge.items()
        } catch {
            errorMessage = "식품 목록을 불러오지 못했어요. 앱을 다시 열어 주세요."
        }
    }

    // MARK: - 알림

    public var canSchedule: Bool { reminderScheduler != nil }

    public func setRemindersEnabled(_ enabled: Bool) async {
        // 설정에서 직접 고른 뒤에는 첫 식품을 넣을 때 다시 묻지 않아요.
        defaults.set(true, forKey: Self.askedRemindersKey)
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
