import Domain
import Foundation
import SwiftData

/// 식품을 기기 안 SwiftData 저장소에 보관해요.
@MainActor
public final class SwiftDataFoodRepository: FoodRepository {
    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    /// - Parameter inMemory: 테스트·UI 테스트용으로 디스크에 저장하지 않아요.
    public init(inMemory: Bool = false) throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        container = try ModelContainer(for: FoodRecord.self, configurations: configuration)
    }

    public func all() throws -> [FoodItem] {
        try context.fetch(FetchDescriptor<FoodRecord>()).map(\.item)
    }

    public func save(_ item: FoodItem) throws {
        if let record = try record(id: item.id) {
            record.update(from: item)
        } else {
            context.insert(FoodRecord(item))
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
