import Foundation
import SQLite3

private let sqliteTransient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

/// SQLite-backed persistence for locally flagged Review Queue asset identifiers.
final class SQLiteReviewQueueStore: ReviewQueueStoring {
    private var db: OpaquePointer?
    private let lock = NSLock()

    init(databasePath: String? = nil) {
        let resolvedPath: String
        if let databasePath {
            resolvedPath = databasePath
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support", isDirectory: true)
            let directory = appSupport.appendingPathComponent("RollTidy", isDirectory: true)
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            resolvedPath = directory.appendingPathComponent("rolltidy.sqlite").path
        }

        var handle: OpaquePointer?
        if sqlite3_open(resolvedPath, &handle) == SQLITE_OK {
            db = handle
            execute("CREATE TABLE IF NOT EXISTS review_queue (local_identifier TEXT PRIMARY KEY, flagged_at REAL NOT NULL);")
        } else if let handle {
            sqlite3_close(handle)
        }
    }

    deinit {
        if let db {
            sqlite3_close(db)
        }
    }

    func fetchFlaggedIDs() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return fetchFlaggedIDsLocked()
    }

    func flag(_ identifiers: [String]) {
        guard !identifiers.isEmpty else { return }
        lock.lock()
        defer { lock.unlock() }
        guard let db else { return }

        let sql = "INSERT OR IGNORE INTO review_queue (local_identifier, flagged_at) VALUES (?, ?);"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            return
        }
        defer { sqlite3_finalize(statement) }

        let timestamp = Date().timeIntervalSince1970
        execute("BEGIN TRANSACTION;")
        for identifier in identifiers {
            sqlite3_reset(statement)
            sqlite3_clear_bindings(statement)
            sqlite3_bind_text(statement, 1, identifier, -1, sqliteTransient)
            sqlite3_bind_double(statement, 2, timestamp)
            sqlite3_step(statement)
        }
        execute("COMMIT;")
    }

    func unflag(_ identifiers: [String]) {
        guard !identifiers.isEmpty else { return }
        lock.lock()
        defer { lock.unlock() }
        unflagLocked(identifiers)
    }

    func prune(keepingValidIDs validIDs: Set<String>) {
        lock.lock()
        defer { lock.unlock() }
        let staleIDs = fetchFlaggedIDsLocked().filter { !validIDs.contains($0) }
        guard !staleIDs.isEmpty else { return }
        unflagLocked(staleIDs)
    }

    // MARK: - Private Helpers

    private func fetchFlaggedIDsLocked() -> [String] {
        guard let db else { return [] }

        let sql = "SELECT local_identifier FROM review_queue ORDER BY flagged_at DESC;"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            return []
        }
        defer { sqlite3_finalize(statement) }

        var results: [String] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            if let cString = sqlite3_column_text(statement, 0) {
                results.append(String(cString: cString))
            }
        }
        return results
    }

    private func unflagLocked(_ identifiers: [String]) {
        guard !identifiers.isEmpty, let db else { return }

        let sql = "DELETE FROM review_queue WHERE local_identifier = ?;"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK, let statement else {
            return
        }
        defer { sqlite3_finalize(statement) }

        execute("BEGIN TRANSACTION;")
        for identifier in identifiers {
            sqlite3_reset(statement)
            sqlite3_clear_bindings(statement)
            sqlite3_bind_text(statement, 1, identifier, -1, sqliteTransient)
            sqlite3_step(statement)
        }
        execute("COMMIT;")
    }

    private func execute(_ sql: String) {
        guard let db else { return }
        sqlite3_exec(db, sql, nil, nil, nil)
    }
}
