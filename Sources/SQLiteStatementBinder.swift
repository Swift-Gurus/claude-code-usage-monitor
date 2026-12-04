import SQLite3

/**
 solid-name: SQLiteStatementBinding
 solid-category: abstraction
 solid-description: Contract for binding typed values to the parameters of a prepared SQLite statement.
 */
protocol SQLiteStatementBinding {
    func bind(_ bindings: [SQLiteBinding], to statement: OpaquePointer)
}

/**
 solid-name: SQLiteStatementBinder
 solid-category: service
 solid-description: Binds integer and text values to the numbered parameters of a prepared SQLite statement.
 */
struct SQLiteStatementBinder: SQLiteStatementBinding {
    private let transientDestructor = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

    func bind(_ bindings: [SQLiteBinding], to statement: OpaquePointer) {
        for (index, binding) in bindings.enumerated() {
            let parameter = Int32(index + 1)
            switch binding {
            case let .int64(value):
                sqlite3_bind_int64(statement, parameter, value)

            case let .text(value):
                sqlite3_bind_text(statement, parameter, value, -1, transientDestructor)
            }
        }
    }
}
