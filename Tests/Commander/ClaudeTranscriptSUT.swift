@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: ClaudeTranscriptSUT
 solid-category: test-fixture
 solid-description: Single entry point that tests use to run the Claude transcript parsers, hiding how the parser graph is built.
 */
struct ClaudeTranscriptSUT {
    private let services: ClaudeTranscriptServices

    init() {
        services = ClaudeTranscriptServicesFactory(fileSystem: FileManager.default).makeServices()
    }

    func parseSession(at url: URL, sessionID: String, workingDir: String) -> SessionUsage? {
        services.sessions.parseSession(at: url, sessionID: sessionID, workingDir: workingDir)
    }

    func parseParentTools(sessionID: String, workingDir: String, projectsDir: URL) -> [String: Int] {
        services.parentTools.parseParentTools(sessionID: sessionID, workingDir: workingDir, projectsDir: projectsDir)
    }

    func parseSubagents(sessionID: String, workingDir: String, projectsDir: URL) -> [String: SourceModelStats] {
        services.subagentCosts.parseSubagents(sessionID: sessionID, workingDir: workingDir, projectsDir: projectsDir)
    }

    func parseSubagents(in dir: URL) -> [String: SourceModelStats] {
        services.directoryCosts.parseSubagents(in: dir)
    }

    func makeMeta(description: String, subagentType: String) -> SubagentMeta {
        SubagentMeta(description: description, subagentType: subagentType)
    }

    func parseSubagentMeta(sessionID: String, workingDir: String, projectsDir: URL) -> [String: SubagentMeta] {
        services.subagentMeta.parseSubagentMeta(sessionID: sessionID, workingDir: workingDir, projectsDir: projectsDir)
    }

    func parseSubagentDetails(in dir: URL) -> [SubagentInfo] {
        parseSubagentDetails(in: dir, meta: [:], worktreeName: "")
    }

    func parseSubagentDetails(in dir: URL, meta: [String: SubagentMeta], worktreeName: String) -> [SubagentInfo] {
        services.subagentDetails.parseSubagentDetails(in: dir, meta: meta, worktreeName: worktreeName)
    }

    func parseBareChildren(parentSessionID: String, in projectDir: URL) -> [SubagentInfo] {
        services.bareChildren.parseBareChildren(parentSessionID: parentSessionID, in: projectDir)
    }

    func resolveProjectRoot(workingDir: String, sessionID: String, projectsDir: URL) -> String {
        services.projectRoots.resolveProjectRoot(workingDir: workingDir, sessionID: sessionID, projectsDir: projectsDir)
    }

    func findSubagentDirs(sessionID: String, workingDir: String, projectsDir: URL) -> [(dir: URL, worktreeName: String?)] {
        services.directories.findSubagentDirs(sessionID: sessionID, workingDir: workingDir, projectsDir: projectsDir)
    }

    func encodeProjectPath(_ path: String) -> String {
        services.pathEncoder.encodeProjectPath(path)
    }
}
