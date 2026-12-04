import Foundation

/**
 solid-name: SubagentDirectoryCostParsing
 solid-category: abstraction
 solid-description: Contract for computing per-model cost and line changes of all subagent transcripts in one directory.
 */
protocol SubagentDirectoryCostParsing {
    func parseSubagents(in dir: URL) -> [String: SourceModelStats]
}

/**
 solid-name: SessionSubagentCostParsing
 solid-category: abstraction
 solid-description: Contract for computing per-model cost and line changes of every subagent and bare child belonging to a session.
 */
protocol SessionSubagentCostParsing {
    func parseSubagents(sessionID: String, workingDir: String, projectsDir: URL?) -> [String: SourceModelStats]
}
