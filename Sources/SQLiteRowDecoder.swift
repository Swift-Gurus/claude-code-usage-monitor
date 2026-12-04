import Foundation
import SQLite3

/**
 solid-name: SQLiteRowDecoding
 solid-category: abstraction
 solid-description: Contract for decoding the current row of a SQLite statement into a Decodable model.
 */
protocol SQLiteRowDecoding {
    func decode<Row: Decodable>(_ type: Row.Type, from statement: OpaquePointer) -> Row?
}

/**
 solid-name: SQLiteRowDecoder
 solid-category: service
 solid-description: Decodes the aliased columns of the current SQLite row into a Decodable model through JSON.
 */
struct SQLiteRowDecoder: SQLiteRowDecoding {
    private let decoder: JSONDecoder

    init(decoder: JSONDecoder) {
        self.decoder = decoder
    }

    func decode<Row: Decodable>(_ type: Row.Type, from statement: OpaquePointer) -> Row? {
        let count = sqlite3_column_count(statement)
        var values: [String: Any] = [:]

        for index in 0 ..< count {
            let key = sqlite3_column_name(statement, index).map(String.init(cString:)) ?? ""
            values[key] = columnValue(from: statement, at: index)
        }

        guard JSONSerialization.isValidJSONObject(values),
              let data = try? JSONSerialization.data(withJSONObject: values)
        else { return nil }

        return try? decoder.decode(type, from: data)
    }

    private func columnValue(from statement: OpaquePointer, at index: Int32) -> Any {
        switch sqlite3_column_type(statement, index) {
        case SQLITE_INTEGER:
            sqlite3_column_int64(statement, index)

        case SQLITE_FLOAT:
            sqlite3_column_double(statement, index)

        case SQLITE_TEXT:
            sqlite3_column_text(statement, index).map(String.init(cString:)) ?? ""

        default:
            NSNull()
        }
    }
}
