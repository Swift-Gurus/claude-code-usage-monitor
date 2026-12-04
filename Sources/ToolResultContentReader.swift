/**
 solid-name: ToolResultContentReading
 solid-category: abstraction
 solid-description: Contract for reading the displayable text of a tool result item.
 */
protocol ToolResultContentReading {
    func content(from item: [String: Any]) -> String?
}

/**
 solid-name: ToolResultContentReader
 solid-category: service
 solid-description: Reads a tool result text from a plain string or from the joined texts of nested items, ignoring empty results.
 */
struct ToolResultContentReader: ToolResultContentReading {
    func content(from item: [String: Any]) -> String? {
        if let text = item["content"] as? String, !text.isEmpty {
            return text
        }
        guard let nested = item["content"] as? [[String: Any]] else {
            return nil
        }
        let joined = nested.compactMap { $0["text"] as? String }.joined(separator: "\n")
        return joined.isEmpty ? nil : joined
    }
}
