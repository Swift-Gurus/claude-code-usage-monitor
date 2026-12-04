import Foundation

/**
 solid-name: CodexSessionAgentBuilder
 solid-category: service
 solid-description: Builds an AgentInfo from a Codex rollout file using its session_meta thread id and sessions folder.
 */
struct CodexSessionAgentBuilder: SessionAgentBuilding {
    private let headerReader: JSONLHeaderReading
    private let inspectorMaker: CodexSessionInspectorMaking
    private let agentMaker: CodexHomeAgentMaking
    private let dateProvider: CurrentDateProviding

    init(
        headerReader: JSONLHeaderReading,
        inspectorMaker: CodexSessionInspectorMaking,
        agentMaker: CodexHomeAgentMaking,
        dateProvider: CurrentDateProviding
    ) {
        self.headerReader = headerReader
        self.inspectorMaker = inspectorMaker
        self.agentMaker = agentMaker
        self.dateProvider = dateProvider
    }

    func makeAgent(from file: URL) -> AgentInfo? {
        guard let codexHome = codexHome(of: file),
              let threadID = threadID(in: file)
        else {
            return nil
        }

        let inspector = inspectorMaker.makeInspector(paths: CodexPaths(homeDirectory: codexHome))
        guard let session = inspector.session(threadID: threadID, now: dateProvider.currentDate()) else {
            return nil
        }
        return agentMaker.makeAgent(from: session, codexHome: codexHome)
    }

    private func codexHome(of file: URL) -> URL? {
        var directory = file.deletingLastPathComponent()
        while directory.path != "/" {
            if directory.lastPathComponent == "sessions" {
                return directory.deletingLastPathComponent()
            }
            directory = directory.deletingLastPathComponent()
        }
        return nil
    }

    private func threadID(in file: URL) -> String? {
        headerReader.readHeaderRecords(at: file)
            .first { $0["type"] as? String == "session_meta" }
            .flatMap { ($0["payload"] as? [String: Any])?["id"] as? String }
    }
}
