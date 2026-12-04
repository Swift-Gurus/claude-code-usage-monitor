import Foundation

/**
 solid-name: DefaultSubagentParser
 solid-category: utility
 solid-description: Parses subagent metadata and session information from storage by delegating to the injected meta, detail and bare
   child parsers.
 */
struct DefaultSubagentParser: SubagentParsing {
    private let metaParser: SubagentMetaParsing
    private let detailParser: SubagentDetailParsing
    private let bareChildParser: BareChildLocating

    init(metaParser: SubagentMetaParsing, detailParser: SubagentDetailParsing, bareChildParser: BareChildLocating) {
        self.metaParser = metaParser
        self.detailParser = detailParser
        self.bareChildParser = bareChildParser
    }

    func parseSubagentMeta(sessionID: String, workingDir: String, projectsDir: URL) -> [String: SubagentMeta] {
        metaParser.parseSubagentMeta(sessionID: sessionID, workingDir: workingDir, projectsDir: projectsDir)
    }

    func parseSubagentDetails(in dir: URL, meta: [String: SubagentMeta], worktreeName: String) -> [SubagentInfo] {
        detailParser.parseSubagentDetails(in: dir, meta: meta, worktreeName: worktreeName)
    }

    func parseBareChildren(parentSessionID: String, in projectDir: URL) -> [SubagentInfo] {
        bareChildParser.parseBareChildren(parentSessionID: parentSessionID, in: projectDir)
    }
}
