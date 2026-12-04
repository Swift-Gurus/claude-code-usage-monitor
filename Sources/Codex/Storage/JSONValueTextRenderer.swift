import Foundation

/**
 solid-name: JSONValueTextRenderer
 solid-category: utility
 solid-description: Renders structured JSON values as deterministic readable text.
 */
struct JSONValueTextRenderer: JSONValueTextRendering {
    func render(_ value: JSONValue) -> String {
        switch value {
        case .null:
            return "null"

        case let .boolean(value):
            return value ? "true" : "false"

        case let .integer(value):
            return String(value)

        case let .number(value):
            return String(value)

        case let .string(value):
            return String(reflecting: value)

        case let .array(values):
            return "[" + values.map(render).joined(separator: ", ") + "]"

        case let .object(values):
            let fields = values.sorted { $0.key < $1.key }.map { key, value in
                String(reflecting: key) + ": " + render(value)
            }
            return "{" + fields.joined(separator: ", ") + "}"
        }
    }
}
