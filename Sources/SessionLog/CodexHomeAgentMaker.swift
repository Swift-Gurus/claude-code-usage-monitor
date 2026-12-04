import Foundation

/**
 solid-name: CodexHomeAgentMaker
 solid-category: service
 solid-description: Converts a Codex session into an AgentInfo tagged with the Codex account identity and the Codex home as its directory.
 */
struct CodexHomeAgentMaker: CodexHomeAgentMaking {
    private let identity: CodexAccountIdentity
    private let pidGenerator: SyntheticPIDGenerating

    init(identity: CodexAccountIdentity, pidGenerator: SyntheticPIDGenerating) {
        self.identity = identity
        self.pidGenerator = pidGenerator
    }

    func makeAgent(from session: CodexSession, codexHome: URL) -> AgentInfo {
        CodexAgentFactory(
            accountID: identity.accountID,
            accountName: identity.accountName,
            claudeDir: codexHome.path,
            pidGenerator: pidGenerator
        ).makeAgent(from: session)
    }
}
