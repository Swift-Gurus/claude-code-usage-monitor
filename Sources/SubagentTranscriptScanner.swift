import Foundation

/**
 solid-name: SubagentTranscriptScanner
 solid-category: utility
 solid-description: Collects the subagents of a session from its main and worktree subagent directories and from bare child sessions.
 */
struct SubagentTranscriptScanner: SubagentTranscriptScanning {
    private let pathEncoder: SessionPathEncoding
    private let subagentParser: SubagentParsing
    private let directoryLocator: DirectoryLocating

    init(pathEncoder: SessionPathEncoding, subagentParser: SubagentParsing, directoryLocator: DirectoryLocating) {
        self.pathEncoder = pathEncoder
        self.subagentParser = subagentParser
        self.directoryLocator = directoryLocator
    }

    func scanSubagents(sessionID: String, workingDir: String, projectsDir: URL) -> [SubagentInfo] {
        var details: [SubagentInfo] = []
        let meta = subagentParser.parseSubagentMeta(sessionID: sessionID, workingDir: workingDir, projectsDir: projectsDir)
        // Check all subagent dirs (main + worktrees)
        let allDirs = directoryLocator.findSubagentDirs(
            sessionID: sessionID,
            workingDir: workingDir,
            projectsDir: projectsDir
        )
        for (subDir, wtName) in allDirs {
            details += subagentParser.parseSubagentDetails(in: subDir, meta: meta, worktreeName: wtName ?? "")
        }
        // Include bare (hook/sdk-cli) sessions linked to this parent
        let encoded = pathEncoder.encodeProjectPath(workingDir)
        let projectDir = projectsDir.appendingPathComponent(encoded)
        details += subagentParser.parseBareChildren(parentSessionID: sessionID, in: projectDir)
        return details
    }
}
