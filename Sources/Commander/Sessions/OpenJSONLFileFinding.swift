import Foundation

/**
 solid-name: OpenJSONLFileFinding
 solid-category: abstraction
 solid-description: Contract for finding which JSONL transcript each given process currently has open.
 */
protocol OpenJSONLFileFinding {
    func findOpenJSONLFiles(pids: [Int]) -> [Int: String]
}

/**
 solid-name: OpenJSONLFileFinder
 solid-category: service
 solid-description: Uses lsof to map process IDs to the top level .jsonl file they have open, ignoring subagent transcripts.
 */
struct OpenJSONLFileFinder: OpenJSONLFileFinding {
    private let runner: ProcessOutputRunning
    private let lsofParser: LsofOutputParsing

    init(runner: ProcessOutputRunning, lsofParser: LsofOutputParsing) {
        self.runner = runner
        self.lsofParser = lsofParser
    }

    /// Returns PID → full path to the .jsonl file.
    func findOpenJSONLFiles(pids: [Int]) -> [Int: String] {
        guard !pids.isEmpty else {
            return [:]
        }
        let pidArg = pids.map(String.init).joined(separator: ",")
        guard let output = runner.run("/usr/sbin/lsof", arguments: ["-a", "-p", pidArg, "-Fn"]) else {
            return [:]
        }

        var result: [Int: String] = [:]
        for record in lsofParser.records(from: output) where record.name.hasSuffix(".jsonl") && !record.name.contains("/subagents/") {
            result[record.pid] = record.name
        }
        return result
    }
}
