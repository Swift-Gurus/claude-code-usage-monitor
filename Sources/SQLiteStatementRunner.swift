import SQLite3

/**
 solid-name: SQLiteStatementRunning
 solid-category: abstraction
 solid-description: Contract for running work against a read-only prepared statement whose resources are released afterwards.
 */
protocol SQLiteStatementRunning {
    func run<Result>(path: String, sql: String, bindings: [SQLiteBinding], body: (OpaquePointer) -> Result) -> Result?
}

/**
 solid-name: SQLiteStatementRunner
 solid-category: service
 solid-description: Opens a database read-only, prepares and binds a statement, runs the work and finalizes the statement and connection.
 */
struct SQLiteStatementRunner: SQLiteStatementRunning {
    private let binder: SQLiteStatementBinding

    init(binder: SQLiteStatementBinding) {
        self.binder = binder
    }

    func run<Result>(path: String, sql: String, bindings: [SQLiteBinding], body: (OpaquePointer) -> Result) -> Result? {
        guard let db = openDatabase(path: path) else {
            return nil
        }
        guard let statement = prepare(sql: sql, db: db) else {
            sqlite3_close(db)
            return nil
        }
        defer {
            sqlite3_finalize(statement)
            sqlite3_close(db)
        }
        binder.bind(bindings, to: statement)
        return body(statement)
    }

    private func openDatabase(path: String) -> OpaquePointer? {
        var db: OpaquePointer?
        guard sqlite3_open_v2(path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else {
            if let db {
                sqlite3_close(db)
            }
            return nil
        }
        return db
    }

    private func prepare(sql: String, db: OpaquePointer) -> OpaquePointer? {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK else {
            if let statement {
                sqlite3_finalize(statement)
            }
            return nil
        }
        return statement
    }
}
