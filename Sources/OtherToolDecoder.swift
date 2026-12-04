/**
 solid-name: OtherToolDecoder
 solid-category: service
 solid-description: Decodes the input of an unrecognized tool into raw strings, flattening lists of dictionaries into sorted key value lines.
 */
struct OtherToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        var raw = input.stringValues
        for (key, list) in input.dictionaryLists {
            raw[key] = list.map(line).joined(separator: "\n")
        }
        return .other(raw: raw)
    }

    private func line(from dictionary: [String: Any]) -> String {
        dictionary.sorted { $0.key < $1.key }
            .compactMap { key, value in (value as? String).map { "\(key): \($0)" } }
            .joined(separator: ", ")
    }
}
