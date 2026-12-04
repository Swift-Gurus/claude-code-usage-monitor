import Foundation

/**
 solid-name: SubagentDetailParsing
 solid-category: abstraction
 solid-description: Contract for parsing the subagent transcripts of a directory into one SubagentInfo per file.
 */
protocol SubagentDetailParsing {
    func parseSubagentDetails(in dir: URL, meta: [String: SubagentMeta], worktreeName: String) -> [SubagentInfo]
}

/**
 solid-name: SubagentDetailParser
 solid-category: service
 solid-description: Builds SubagentInfo details for every subagent transcript in a directory, enriched with parent session meta and the
   worktree name and sorted by cost descending.
 */
struct SubagentDetailParser: SubagentDetailParsing {
    private let files: JSONLFileListing
    private let summarizer: SubagentTranscriptSummarizing

    init(files: JSONLFileListing, summarizer: SubagentTranscriptSummarizing) {
        self.files = files
        self.summarizer = summarizer
    }

    func parseSubagentDetails(in dir: URL, meta: [String: SubagentMeta], worktreeName: String) -> [SubagentInfo] {
        var results: [SubagentInfo] = []
        for file in files.jsonlFiles(in: dir) {
            guard let summary = summarizer.summarize(file: file) else { continue }

            let agentID = file.deletingPathExtension().lastPathComponent
            let agentMeta = meta[agentID]
            results.append(SubagentInfo(
                agentID: agentID,
                model: summary.displayModel,
                cost: summary.cost,
                lastInputTokens: summary.lastInputTokens,
                linesAdded: summary.linesAdded,
                linesRemoved: summary.linesRemoved,
                toolCounts: summary.toolCounts,
                description: agentMeta?.description ?? "",
                subagentType: agentMeta?.subagentType ?? "",
                lastModified: summary.lastModified,
                worktreeName: worktreeName
            ))
        }
        return results.sorted { $0.cost > $1.cost }
    }
}
