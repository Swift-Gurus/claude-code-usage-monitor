/**
 solid-name: ToolInput
 solid-category: model
 solid-description: Wraps a tool input dictionary and reads typed values with defaults, so tool decoders stay free of casting details.
 */
struct ToolInput {
    private let values: [String: Any]

    /// String and number values in their string form; every other value kind is dropped.
    var stringValues: [String: String] {
        var raw: [String: String] = [:]
        for (key, val) in values {
            if let s = val as? String {
                raw[key] = s
            } else if let n = val as? Int {
                raw[key] = String(n)
            } else if let d = val as? Double {
                raw[key] = String(d)
            }
        }
        return raw
    }

    /// Values that are lists of dictionaries, keyed by their input key.
    var dictionaryLists: [String: [[String: Any]]] {
        values.compactMapValues { $0 as? [[String: Any]] }
    }

    init(_ values: [String: Any]) {
        self.values = values
    }

    func string(_ key: String) -> String {
        values[key] as? String ?? ""
    }

    func int(_ key: String) -> Int? {
        values[key] as? Int
    }

    func flag(_ key: String) -> Bool {
        values[key] as? Bool ?? false
    }

    func dictionaries(_ key: String) -> [[String: Any]] {
        values[key] as? [[String: Any]] ?? []
    }
}
