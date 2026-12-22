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
final class FailingFoodRepository: FoodRepository {
    struct Failure: Error {}
    func all() throws -> [FoodItem] { throw Failure() }
    func save(_ item: FoodItem) throws { throw Failure() }
    func delete(id: UUID) throws { throw Failure() }
}

@MainActor
final class FridgeUseCasesTests: XCTestCase {
    func testSaveTrimsNameAndKeepsQuantityPositive() throws {
        let repository = InMemoryFoodRepository()
        let useCases = FridgeUseCases(repository: repository)
        try useCases.save(FoodItem(name: "  우유 \n", expiryDate: Date(), quantity: 0))
        XCTAssertEqual(try useCases.items().first?.name, "우유")
        XCTAssertEqual(try useCases.items().first?.quantity, 1)
    }

    func testCloseAndRestore() throws {
        let repository = InMemoryFoodRepository()
        let closedAt = date("2026-12-16 12:00")
        let useCases = FridgeUseCases(repository: repository, now: { closedAt })
        let item = FoodItem(name: "두부", expiryDate: Date())
        try useCases.save(item)
        try useCases.close(item, as: .discarded)
        XCTAssertEqual(try useCases.items().first?.state, .discarded)
        XCTAssertEqual(try useCases.items().first?.closedAt, closedAt)
        try useCases.restore(try useCases.items()[0])
        XCTAssertEqual(try useCases.items().first?.state, .stored)
        XCTAssertNil(try useCases.items().first?.closedAt)
        try useCases.delete(item)
        XCTAssertTrue(try useCases.items().isEmpty)
    }

    func testCloseIgnoresUnsavedEdits() throws {
        let repository = InMemoryFoodRepository()
        let useCases = FridgeUseCases(repository: repository)
        var item = FoodItem(name: "두부", expiryDate: Date(), quantity: 2)
        try useCases.save(item)
        item.name = ""
        item.quantity = 9
        try useCases.close(item, as: .consumed)
        let closed = try XCTUnwrap(try useCases.items().first)
        XCTAssertEqual(closed.name, "두부")
        XCTAssertEqual(closed.quantity, 2)
        XCTAssertEqual(closed.state, .consumed)
    }

    func testWriteFailuresAreReported() {
        let useCases = FridgeUseCases(repository: FailingFoodRepository())
        let item = FoodItem(name: "우유", expiryDate: Date())
        XCTAssertThrowsError(try useCases.items())
        XCTAssertThrowsError(try useCases.save(item))
        XCTAssertThrowsError(try useCases.delete(item))
        XCTAssertThrowsError(try useCases.close(item, as: .consumed))
    }
}
