import Domain
import Foundation
import SwiftData

/// 식품을 기기 안 SwiftData 저장소에 보관해요.
@MainActor
public final class SwiftDataFoodRepository: FoodRepository {
    private let container: ModelContainer
    private let calendar: () -> Calendar
    private var context: ModelContext { container.mainContext }

    /// - Parameters:
    ///   - inMemory: 테스트·UI 테스트용으로 디스크에 저장하지 않아요.
    ///   - calendar: 소비기한 날짜를 읽고 쓸 때 쓰는 달력. 기본은 그때그때의 시간대.
    public init(inMemory: Bool = false, calendar: @escaping () -> Calendar = { .current }) throws {
        self.calendar = calendar
        let configuration = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        container = try ModelContainer(for: FoodRecord.self, configurations: configuration)
    }

    public func all() throws -> [FoodItem] {
        try context.fetch(FetchDescriptor<FoodRecord>()).map { $0.item(calendar: calendar()) }
    }

    public func save(_ item: FoodItem) throws {
        if let record = try record(id: item.id) {
            record.update(from: item, calendar: calendar())
        } else {
            context.insert(FoodRecord(item, calendar: calendar()))
        }
        try context.save()
    }

    public func delete(id: UUID) throws {
        guard let record = try record(id: id) else { return }
        context.delete(record)
        try context.save()
    }

    private func record(id: UUID) throws -> FoodRecord? {
        var descriptor = FetchDescriptor<FoodRecord>(predicate: #Predicate { $0.id == id })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }
}
