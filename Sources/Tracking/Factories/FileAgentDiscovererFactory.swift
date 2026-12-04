import Foundation

/**
 solid-name: FileAgentDiscovererFactory
 solid-category: factory
 solid-description: Builds the discoverer of CLI and Commander agents with the real file system, process liveness check and ps verification.
 */
struct FileAgentDiscovererFactory {
    private let worktreeMarkers = [".claude-worktrees/", ".claude/worktrees/"]

    func makeDiscoverer(transcripts: ClaudeTranscriptServices) -> FileAgentDiscovering {
        let dayDirectories = UsageDayDirectoryResolver()
        return ClaudeFileAgentDiscoverer(
            candidates: LiveAgentCandidateCollector(
                locator: UsageAgentFileLocator(fileSystem: FileManager.default, directories: dayDirectories, sources: [.cli, .commander]),
                decoder: JSONAgentFileDecoder(decoder: JSONDecoder()),
                liveness: POSIXProcessChecker()
            ),
            filter: ClaudeProcessCandidateFilter(verifier: makeVerifier()),
            mapper: AgentFileAgentMapper(
                projectRoots: transcripts.projectRoots,
                worktrees: WorktreeNameExtractor(markers: worktreeMarkers)
            ),
            projects: ProjectAssociationWriter(directories: dayDirectories)
        )
    }

    private func makeVerifier() -> ClaudePIDVerifying {
        PSClaudePIDVerifier(runner: ProcessOutputRunner(), parser: PSOutputParser(), matcher: ClaudeCommandMatcher())
    }
}
