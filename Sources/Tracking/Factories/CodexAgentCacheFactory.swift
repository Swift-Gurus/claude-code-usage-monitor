import Foundation

/**
 solid-name: CodexAgentCacheFactory
 solid-category: factory
 solid-description: Builds the Codex agent cache for a Codex session source, with the Codex account identity, a stable pseudo process id
   generator and a utility queue for the background fetch.
 */
struct CodexAgentCacheFactory {
    func makeCache(sessions: CodexSessionInspecting) -> CodexAgentCache {
        let identity = CodexAccountIdentity()
        return CodexAgentCache(
            sessions: sessions,
            agentFactory: CodexAgentFactory(
                accountID: identity.accountID,
                accountName: identity.accountName,
                claudeDir: sessions.homePath,
                // 17. creaing syntheticPID
                pidGenerator: DJB2SyntheticPIDGenerator(offset: CodexAgentFactory.defaultPIDOffset)
            ),
            clock: SystemCurrentDateProvider(),
            queue: DispatchQueue(label: "com.swiftgurus.codexFetch", qos: .utility)
        )
    }
}
