import Foundation

/**
 solid-name: ClaudeSessionAgentBuilder
 solid-category: service
 solid-description: Builds an AgentInfo from a Claude session file at projects/encoded-cwd/session.jsonl, else nothing.
 */
struct ClaudeSessionAgentBuilder: SessionAgentBuilding {
    private let headerReader: JSONLHeaderReading
    private let pathEncoder: SessionPathEncoding
    private let accountMatcher: AccountMatching
    private let pidGenerator: SyntheticPIDGenerating
    private let modificationDates: FileModificationDateReading

    init(
        headerReader: JSONLHeaderReading,
        pathEncoder: SessionPathEncoding,
        accountMatcher: AccountMatching,
        pidGenerator: SyntheticPIDGenerating,
        modificationDates: FileModificationDateReading
    ) {
        self.headerReader = headerReader
        self.pathEncoder = pathEncoder
        self.accountMatcher = accountMatcher
        self.pidGenerator = pidGenerator
        self.modificationDates = modificationDates
    }

    func makeAgent(from file: URL) -> AgentInfo? {
        let header = ClaudeSessionHeader(records: headerReader.readHeaderRecords(at: file))
        guard let layout = ClaudeSessionLayout(file: file),
              let cwd = header.workingDir,
              pathEncoder.encodeProjectPath(cwd) == layout.projectDirName
        else {
            return nil
        }

        let account = accountMatcher.matchingAccount(claudeDir: layout.claudeDir)
        let updatedAt = modificationDates.modificationDate(of: file) ?? Date()

        return AgentInfo(
            pid: pidGenerator.generatePID(for: layout.sessionID),
            model: header.model,
            agentName: "",
            contextPercent: 0,
            contextWindow: 0,
            cost: 0,
            linesAdded: 0,
            linesRemoved: 0,
            workingDir: cwd,
            sessionID: layout.sessionID,
            durationMs: 0,
            apiDurationMs: 0,
            updatedAt: updatedAt.timeIntervalSince1970,
            cpuUsage: 0,
            isIdle: true,
            source: .cli,
            accountID: account?.id ?? UUID(),
            accountName: account?.displayName ?? "Default",
            claudeDir: layout.claudeDir
        )
    }
}
