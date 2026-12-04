import Foundation

/**
 solid-name: SubagentStatsReader
 solid-category: crud
 solid-description: Reads a PID's .subagents.json file into per-model subagent stats.
 */
struct SubagentStatsReader {
    /// Returns the per-model stats of the file, or an empty map when it is missing, unreadable or empty.
    func stats(at file: URL) -> [String: SourceModelStats] {
        guard let data = try? Data(contentsOf: file),
              let stats = try? JSONDecoder().decode([String: SourceModelStats].self, from: data) else {
            return [:]
        }
        return stats
    }
}
