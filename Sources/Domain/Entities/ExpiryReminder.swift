import Foundation

/// 하루에 하나씩 보내는 소비기한 로컬 알림.
public struct ExpiryReminder: Equatable, Sendable {
    public static let idPrefix = "expiry."

    public var id: String
    public var date: DateComponents
    public var title: String
    public var body: String
    public var itemIDs: [UUID]

    public init(id: String, date: DateComponents, title: String, body: String, itemIDs: [UUID]) {
        self.id = id
        self.date = date
        self.title = title
        self.body = body
        self.itemIDs = itemIDs
    }
}
