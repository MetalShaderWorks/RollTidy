import XCTest
@testable import RollTidy

final class SQLiteReviewQueueStoreTests: XCTestCase {
    func testFlagAndFetchDeduplicatesIdentifiers() {
        let store = SQLiteReviewQueueStore(databasePath: ":memory:")

        store.flag(["asset-1", "asset-2"])
        store.flag(["asset-2", "asset-3"])

        let flagged = Set(store.fetchFlaggedIDs())
        XCTAssertEqual(flagged, ["asset-1", "asset-2", "asset-3"])
    }

    func testUnflagRemovesOnlySpecifiedIdentifiers() {
        let store = SQLiteReviewQueueStore(databasePath: ":memory:")
        store.flag(["asset-1", "asset-2", "asset-3"])

        store.unflag(["asset-2"])

        let flagged = Set(store.fetchFlaggedIDs())
        XCTAssertEqual(flagged, ["asset-1", "asset-3"])
    }

    func testPruneRemovesDeletedAssets() {
        let store = SQLiteReviewQueueStore(databasePath: ":memory:")
        store.flag(["asset-1", "asset-2", "asset-3"])

        store.prune(keepingValidIDs: ["asset-1", "asset-3"])

        let flagged = Set(store.fetchFlaggedIDs())
        XCTAssertEqual(flagged, ["asset-1", "asset-3"])
    }

    func testPersistenceRoundTripWithTempFile() throws {
        let tempDir = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempDir) }

        let dbPath = tempDir.appendingPathComponent("test-rolltidy.sqlite").path

        do {
            let store1 = SQLiteReviewQueueStore(databasePath: dbPath)
            store1.flag(["asset-a", "asset-b"])
        }

        let store2 = SQLiteReviewQueueStore(databasePath: dbPath)
        XCTAssertEqual(Set(store2.fetchFlaggedIDs()), ["asset-a", "asset-b"])
    }
}
