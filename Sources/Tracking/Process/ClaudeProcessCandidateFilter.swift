import Foundation

/**
 solid-name: ClaudeProcessCandidateFilter
 solid-category: service
 solid-description: Keeps the agent candidates whose process id is a verified Claude process. Agent files of other processes are left on
   disk because usage deduplication needs their session id.
 */
struct ClaudeProcessCandidateFilter: AgentCandidateFiltering {
    private let verifier: ClaudePIDVerifying

    init(verifier: ClaudePIDVerifying) {
        self.verifier = verifier
    }

    func filter(_ candidates: [AgentCandidate]) -> [AgentCandidate] {
        // Single ps call to verify which PIDs are actually claude (handles PID reuse)
        let claudePIDs = verifier.verifiedPIDs(among: candidates.map(\.json.pid))
        // 18. filtering candidates if filter changes, the class changes
        // Don't delete agent.json for non-claude PIDs either —
        // session_id is needed for cost deduplication in UsageData.
        return candidates.filter { claudePIDs.contains($0.json.pid) }
    }
}
