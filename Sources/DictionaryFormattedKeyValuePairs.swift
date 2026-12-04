extension [String: String] {
    /// Sorted "key: value" lines, one per entry — the shared display format for raw tool-input dictionaries.
    func formattedKeyValuePairs() -> String {
        sorted { $0.key < $1.key }.map { "\($0.key): \($0.value)" }.joined(separator: "\n")
    }
}
