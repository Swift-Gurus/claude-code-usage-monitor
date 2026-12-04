import Foundation

/**
 solid-name: SubagentDetailCollector
 solid-category: service
 solid-description: Parses the subagent details of every subagent folder, enriched with the parent session meta and the worktree name, and
   appends the already parsed bare children.
 */
struct SubagentDetailCollector: SubagentDetailCollecting {
    private let metaParser: SubagentMetaParsing
    private let detailParser: SubagentDetailParsing

    init(metaParser: SubagentMetaParsing, detailParser: SubagentDetailParsing) {
        self.metaParser = metaParser
        self.detailParser = detailParser
    }

    func details(
        for agent: AgentInfo,
        directories: [(dir: URL, worktreeName: String?)],
        bareChildren: [SubagentInfo]
    ) -> [SubagentInfo] {
        // 43. loop for writing per sub-agent
        // Write per-subagent detail for drill-down view (merge from all dirs)
        let meta = metaParser.parseSubagentMeta(
            sessionID: agent.sessionID,
            workingDir: agent.workingDir,
            projectsDir: agent.projectsDir
        )
        let directoryDetails = directories.flatMap { directory in
            detailParser.parseSubagentDetails(in: directory.dir, meta: meta, worktreeName: directory.worktreeName ?? "")
        }
        // Append already-parsed bare children (no second scan needed)
        return directoryDetails + bareChildren
    }
}
