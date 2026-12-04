import Foundation

/**
 solid-name: ClaudeTranscriptServicesFactory
 solid-category: factory
 solid-description: Builds the Claude transcript service graph from the file system. Wires locators, trackers, scanners and the session,
   subagent, bare child, meta and tool parsers.
 */
struct ClaudeTranscriptServicesFactory {
    private let fileSystem: FileSystemProviding

    init(fileSystem: FileSystemProviding) {
        self.fileSystem = fileSystem
    }

    func makeServices() -> ClaudeTranscriptServices {
        let encoder = SessionPathEncoderAdapter()
        let modelResolver = ClaudeModelAdapter()
        let projects = ClaudeProjectLocator(
            defaultProjectsDir: fileSystem.homeDirectoryForCurrentUser.appendingPathComponent(".claude/projects"),
            pathEncoder: encoder
        )
        let directories = SubagentDirectoryLocator(
            fileSystem: fileSystem,
            pathEncoder: encoder,
            worktrees: WorktreeProjectLocator(fileSystem: fileSystem, pathEncoder: encoder)
        )
        let reading = TranscriptReadingFactory(fileSystem: fileSystem, modelResolver: modelResolver)
        let subagents = SubagentParserFactory(reading: reading, modelResolver: modelResolver)
        let sessions = SessionParserFactory(reading: reading, modelResolver: modelResolver, projects: projects)
        let bareChildren = subagents.makeBareChildParser()
        let directoryCosts = subagents.makeDirectoryCostParser()
        let subagentCosts = SessionSubagentCostParser(
            projects: projects,
            directories: directories,
            directoryCosts: directoryCosts,
            bareChildren: bareChildren
        )
        return ClaudeTranscriptServices(
            pathEncoder: encoder,
            projects: projects,
            projectRoots: ProjectRootResolver(projects: projects, fileSystem: fileSystem),
            directories: directories,
            sessions: sessions.makeSessionParser(subagentCosts: subagentCosts),
            subagentCosts: subagentCosts,
            directoryCosts: directoryCosts,
            bareChildren: bareChildren,
            subagentMeta: sessions.makeMetaParser(),
            subagentDetails: subagents.makeDetailParser(),
            parentTools: sessions.makeParentToolParser()
        )
    }
}
