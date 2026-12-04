import Foundation

/**
 solid-name: LiveAgentCandidateCollector
 solid-category: service
 solid-description: Locates and decodes the agent files of each account and keeps those whose process is alive. Agent files of dead
   processes are kept on disk because usage deduplication needs their session id.
 */
struct LiveAgentCandidateCollector: AgentCandidateCollecting {
    private let locator: AgentFileLocating
    private let decoder: AgentFileDecoding
    private let liveness: ProcessLivenessChecking

    init(locator: AgentFileLocating, decoder: AgentFileDecoding, liveness: ProcessLivenessChecking) {
        self.locator = locator
        self.decoder = decoder
        self.liveness = liveness
    }

    func candidates(accounts: [Account], day: String) -> [AgentCandidate] {
        // 5. Preparing candidates, the algorythm itself. If layout changes the class need to change
        accounts.flatMap { account in
            locator.agentFiles(for: account, day: day).compactMap { file in
                // Quick liveness check (no subprocess) — skip dead processes
                // but do NOT delete agent.json: UsageData needs the session_id
                // for cross-PID deduplication of cumulative costs.

                // 9. filtering the candidates based on the proccess. If filter changes, the class need to change
                guard let json = decoder.decode(at: file.url),
                      liveness.isAlive(pid: Int32(json.pid))
                else {
                    return nil
                }
                return AgentCandidate(json: json, source: file.source, account: account)
            }
        }
    }
}
