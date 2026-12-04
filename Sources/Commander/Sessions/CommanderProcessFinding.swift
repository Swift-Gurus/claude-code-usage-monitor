import Foundation

/**
 solid-name: CommanderProcessFinding
 solid-category: abstraction
 solid-description: Contract for finding the claude processes launched by Commander together with their working directories.
 */
protocol CommanderProcessFinding {
    func findClaudeProcesses() -> [Int: String]
}

/**
 solid-name: CommanderProcessFinder
 solid-category: service
 solid-description: Finds claude processes whose parent is Commander using ps and reads their working directories with lsof.
 */
struct CommanderProcessFinder: CommanderProcessFinding {
    private let runner: ProcessOutputRunning
    private let lsofParser: LsofOutputParsing

    init(runner: ProcessOutputRunning, lsofParser: LsofOutputParsing) {
        self.runner = runner
        self.lsofParser = lsofParser
    }

    /// Uses PPID to identify Commander-spawned processes, then `lsof` to get CWDs.
    func findClaudeProcesses() -> [Int: String] {
        // Step 1: Get all processes with PID, PPID, and command
        let pids = commanderChildClaudePIDs()
        guard !pids.isEmpty else {
            return [:]
        }

        // Step 2: Get working directories via lsof (batch all PIDs)
        let pidArg = pids.map(String.init).joined(separator: ",")
        guard let lsofOutput = runner.run("/usr/sbin/lsof", arguments: ["-a", "-p", pidArg, "-d", "cwd", "-Fn"]) else {
            return [:]
        }

        // Parse lsof -Fn output: "p<pid>" lines followed by "n<path>" lines
        var result: [Int: String] = [:]
        for record in lsofParser.records(from: lsofOutput) where record.name.hasPrefix("/") {
            result[record.pid] = record.name
        }
        return result
    }

    private func commanderChildClaudePIDs() -> [Int] {
        guard let psOutput = runner.run("/bin/ps", arguments: ["-e", "-o", "pid,ppid,comm"]) else {
            return []
        }
        let rows = psOutput.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }

        // Build a set of Commander PIDs (any process whose comm contains "Commander")
        var commanderPIDs: Set<Int> = []
        for row in rows {
            let isCommander = row.contains("Commander.app") || row.hasSuffix("/Commander")
            if isCommander, let pid = Int(row.split(separator: " ", maxSplits: 1).first ?? "") {
                commanderPIDs.insert(pid)
            }
        }

        // Find claude processes whose parent is Commander
        return rows.compactMap { row -> Int? in
            guard row.hasSuffix("/claude") || row.hasSuffix(" claude") else {
                return nil
            }
            let parts = row.split(separator: " ", maxSplits: 2)
            guard parts.count >= 2,
                  let pid = Int(parts[0]),
                  let ppid = Int(parts[1]),
                  commanderPIDs.contains(ppid) else { return nil }
            return pid
        }
    }
}
