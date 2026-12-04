import Foundation

/**
 solid-name: JSONValueDictionaryConverter
 solid-category: service
 solid-description: Converts structured JSON values into dictionary values.
 */
struct JSONValueDictionaryConverter: JSONValueDictionaryConverting {
    func dictionary(from values: [String: JSONValue]) -> [String: Any] {
        values.compactMapValues(convert)
    }

    private func convert(_ value: JSONValue) -> Any? {
        switch value {
        case .null:
            nil

        case let .boolean(value):
            value

        case let .integer(value):
            value

        case let .number(value):
            value

        case let .string(value):
            value

        case let .array(values):
            values.compactMap(convert)

        case let .object(values):
            values.compactMapValues(convert)
        }
    }
}
