import Foundation

/**
 solid-name: SubagentParsing
 solid-category: abstraction
 solid-description: Contract for extracting subagent information from session sources.
 */
protocol SubagentParsing {
    func parseSubagentMeta(sessionID: String, workingDir: String, projectsDir: URL) -> [String: SubagentMeta]
    func parseSubagentDetails(in dir: URL, meta: [String: SubagentMeta], worktreeName: String) -> [SubagentInfo]
    func parseBareChildren(parentSessionID: String, in projectDir: URL) -> [SubagentInfo]
}
