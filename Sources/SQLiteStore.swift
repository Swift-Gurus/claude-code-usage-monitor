import Foundation
import SQLite3

/**
 solid-name: SQLQuery
 solid-category: model
 solid-description: Small SQL builder that keeps SELECT/FROM/WHERE/ORDER BY readable in calling code while centralizing query string assembly.
 */
struct SQLQuery {
    let select: [String]
    let from: String
    let `where`: String?
    let orderBy: String?
    let limit: Int?

    var sql: String {
        var parts = [
            "SELECT " + select.joined(separator: ", "),
            "FROM \(from)"
        ]

        if let `where`, !`where`.isEmpty {
            parts.append("WHERE \(`where`)")
        }

        if let orderBy, !orderBy.isEmpty {
            parts.append("ORDER BY \(orderBy)")
        }

        if let limit {
            parts.append("LIMIT \(limit)")
        }

        return parts.joined(separator: "\n")
    }

    init(
        select: [String],
        from: String,
        where: String?,
        orderBy: String?,
        limit: Int?
    ) {
        self.select = select
        self.from = from
        self.where = `where`
        self.orderBy = orderBy
        self.limit = limit
    }
}

/**
 solid-name: SQLiteBinding
 solid-category: model
 solid-description: Typed bind values for SQLite prepared statements.
 */
enum SQLiteBinding {
    case int64(Int64)
    case text(String)
}

/**
 solid-name: SQLiteReading
 solid-category: abstraction
 solid-description: Contract for executing read-only SQLite queries and decoding rows into Decodable models.
 */
protocol SQLiteReading {
    func fetchAll<Row: Decodable>(
        _ type: Row.Type,
        query: SQLQuery,
        bindings: [SQLiteBinding]
    ) -> [Row]

    func fetchOne<Row: Decodable>(
        _ type: Row.Type,
        query: SQLQuery,
        bindings: [SQLiteBinding]
    ) -> Row?

    func fetchAll<Row: Decodable>(
        _ type: Row.Type,
        sql: String,
        bindings: [SQLiteBinding]
    ) -> [Row]

    func fetchOne<Row: Decodable>(
        _ type: Row.Type,
        sql: String,
        bindings: [SQLiteBinding]
    ) -> Row?
}

/**
 solid-name: SQLiteDatabase
 solid-category: service
 solid-description: Minimal read-only SQLite wrapper that decodes aliased columns into Decodable models. This keeps query syntax close to SQL while
    avoiding manual positional row mapping.
 */
struct SQLiteDatabase: SQLiteReading {
    private let path: String
    private let statementRunner: SQLiteStatementRunning
    private let rowDecoder: SQLiteRowDecoding

    init(path: String, statementRunner: SQLiteStatementRunning, rowDecoder: SQLiteRowDecoding) {
        self.path = path
        self.statementRunner = statementRunner
        self.rowDecoder = rowDecoder
    }

    func fetchAll<Row: Decodable>(
        _ type: Row.Type,
        query: SQLQuery,
        bindings: [SQLiteBinding]
    ) -> [Row] {
        fetchAll(type, sql: query.sql, bindings: bindings)
    }

    func fetchOne<Row: Decodable>(
        _ type: Row.Type,
        query: SQLQuery,
        bindings: [SQLiteBinding]
    ) -> Row? {
        fetchOne(type, sql: query.sql, bindings: bindings)
    }

    func fetchAll<Row: Decodable>(
        _ type: Row.Type,
        sql: String,
        bindings: [SQLiteBinding]
    ) -> [Row] {
        statementRunner.run(path: path, sql: sql, bindings: bindings) { statement in
            var result: [Row] = []
            while sqlite3_step(statement) == SQLITE_ROW {
                result.append(contentsOf: rowDecoder.decode(type, from: statement).map { [$0] } ?? [])
            }
            return result
        } ?? []
    }

    func fetchOne<Row: Decodable>(
        _ type: Row.Type,
        sql: String,
        bindings: [SQLiteBinding]
    ) -> Row? {
        fetchAll(type, sql: sql, bindings: bindings).first
    }
}
