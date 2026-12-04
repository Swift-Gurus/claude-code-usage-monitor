@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: SubagentCostParserStub
 solid-category: test-double
 solid-description: Supplies fixed per model subagent stats for any session.
 */
struct SubagentCostParserStub: SessionSubagentCostParsing {
    let stats: [String: SourceModelStats]

    func parseSubagents(sessionID _: String, workingDir _: String, projectsDir _: URL?) -> [String: SourceModelStats] {
        stats
    }
}
