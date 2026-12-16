import Domain
import XCTest

@MainActor
final class InMemoryFoodRepository: FoodRepository {
    var storage: [UUID: FoodItem] = [:]
    func all() throws -> [FoodItem] { Array(storage.values) }
    func save(_ item: FoodItem) throws { storage[item.id] = item }
    func delete(id: UUID) throws { storage[id] = nil }
}

@MainActor
final class FridgeUseCasesTests: XCTestCase {
    func testSaveTrimsNameAndKeepsQuantityPositive() {
        let repository = InMemoryFoodRepository()
        let useCases = FridgeUseCases(repository: repository)
        useCases.save(FoodItem(name: "  우유 \n", expiryDate: Date(), quantity: 0))
        XCTAssertEqual(useCases.items().first?.name, "우유")
        XCTAssertEqual(useCases.items().first?.quantity, 1)
    }

    func testCloseAndRestore() {
        let repository = InMemoryFoodRepository()
        let closedAt = date("2026-12-16 12:00")
        let useCases = FridgeUseCases(repository: repository, now: { closedAt })
        let item = FoodItem(name: "두부", expiryDate: Date())
        useCases.save(item)
        useCases.close(item, as: .discarded)
        XCTAssertEqual(useCases.items().first?.state, .discarded)
        XCTAssertEqual(useCases.items().first?.closedAt, closedAt)
        useCases.restore(useCases.items()[0])
        XCTAssertEqual(useCases.items().first?.state, .stored)
        XCTAssertNil(useCases.items().first?.closedAt)
        useCases.delete(item)
        XCTAssertTrue(useCases.items().isEmpty)
    }
}
