import Foundation

/**
 solid-name: PSOutputParser
 solid-category: service
 solid-description: Parses the pid and command columns printed by ps into process entries, skipping lines that do not fit the format.
 */
struct PSOutputParser: ProcessListParsing {
    func parse(_ output: String) -> [ProcessEntry] {
        // 12. parsing the response, if the response format changes the class changes
        output.split(separator: "\n").compactMap { line in
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            let parts = trimmed.split(maxSplits: 1) { $0.isWhitespace }
            guard parts.count == 2,
                  let pid = Int(parts[0])
            else {
                return nil
            }
            return ProcessEntry(pid: pid, command: String(parts[1]))
        }
    }
}
