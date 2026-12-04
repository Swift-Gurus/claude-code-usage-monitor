import Foundation

/**
 solid-name: SQLiteDatabaseFactory
 solid-category: factory
 solid-description: Creates read-only SQLite databases with the statement runner, binder and row decoder wired in.
 */
struct SQLiteDatabaseFactory {
    func makeDatabase(path: String) -> SQLiteDatabase {
        SQLiteDatabase(
            path: path,
            statementRunner: SQLiteStatementRunner(binder: SQLiteStatementBinder()),
            rowDecoder: SQLiteRowDecoder(decoder: JSONDecoder())
        )
    }
}
