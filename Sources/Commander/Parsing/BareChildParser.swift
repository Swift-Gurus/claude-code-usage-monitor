import Foundation

/**
 solid-name: BareChildParser
 solid-category: service
 solid-description: Parses bare sdk-cli hook sessions in a project directory that are children of a parent session. Bare sessions live at
   the project root, not in a subagents folder, and are linked to their parent by a spawned-by prefix in the first user message.
 */
struct BareChildParser: BareChildLocating {
    private let files: JSONLFileListing
    private let matcher: BareChildMatching
    private let summarizer: SubagentTranscriptSummarizing

    init(files: JSONLFileListing, matcher: BareChildMatching, summarizer: SubagentTranscriptSummarizing) {
        self.files = files
        self.matcher = matcher
        self.summarizer = summarizer
    }

    func parseBareChildren(parentSessionID: String, in projectDir: URL) -> [SubagentInfo] {
        var results: [SubagentInfo] = []
        for file in files.jsonlFiles(in: projectDir) {
            let sessionID = file.deletingPathExtension().lastPathComponent
            guard sessionID != parentSessionID,
                  matcher.isBareChild(file, parentSessionID: parentSessionID),
                  let summary = summarizer.summarize(file: file)
            else { continue }

            results.append(SubagentInfo(
                agentID: sessionID,
                model: summary.displayModel,
                cost: summary.cost,
                lastInputTokens: summary.lastInputTokens,
                linesAdded: summary.linesAdded,
                linesRemoved: summary.linesRemoved,
                toolCounts: summary.toolCounts,
                description: summary.aiTitle,
                subagentType: "",
                lastModified: summary.lastModified,
                worktreeName: "",
                sourceLabel: "Hook"
            ))
        }
        return results
    }
}
