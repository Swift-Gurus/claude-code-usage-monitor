import Foundation

/**
 solid-name: CommanderDataWriter
 solid-category: service
 solid-description: Discovers active Commander sessions and writes their .dat and .agent.json files so they appear in UsageData and
   AgentTracker pipelines. Separated from cleanup and from the JSONL fallback to isolate the active session data pipeline concern.
 */
struct CommanderDataWriter {
    private let sessionFinder: SessionFinding
    private let jsonlParser: JSONLSessionParsing
    private let fileWriter: SessionFileWriting

    init(
        sessionFinder: SessionFinding,
        jsonlParser: JSONLSessionParsing,
        fileWriter: SessionFileWriting
    ) {
        self.sessionFinder = sessionFinder
        self.jsonlParser = jsonlParser
        self.fileWriter = fileWriter
    }

    func writeAgentData(in todayDir: URL, projectsDir: URL?) {
        let activeSessions = sessionFinder.findActiveSessions(projectsDir: projectsDir)
        guard !activeSessions.isEmpty else {
            return
        }

        for session in activeSessions {
            guard let usage = jsonlParser.parseSession(
                at: session.jsonlURL,
                sessionID: session.sessionID,
                workingDir: session.workingDir
            ) else { continue }

            fileWriter.writeSessionFiles(pid: session.pid, usage: usage, todayDir: todayDir)
        }
    }
}
