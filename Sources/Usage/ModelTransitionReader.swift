import Foundation

/**
 solid-name: ModelTransitionReader
 solid-category: crud
 solid-description: Reads a PID's .models file, one tab-separated cost, lines added, lines removed and model per line, into model transitions.
 */
struct ModelTransitionReader {
    /// Returns the transitions of the file, or an empty list when it is missing or unreadable.
    func transitions(at file: URL) -> [ModelTransition] {
        guard let content = try? String(contentsOf: file, encoding: .utf8) else {
            return []
        }
        return content.split(separator: "\n").compactMap { line -> ModelTransition? in
            let cols = line.split(separator: "\t", maxSplits: 3)
            guard cols.count >= 4 else {
                return nil
            }
            return ModelTransition(
                cost: Double(cols[0]) ?? 0,
                linesAdded: Int(cols[1]) ?? 0,
                linesRemoved: Int(cols[2]) ?? 0,
                model: String(cols[3])
            )
        }
    }
}
