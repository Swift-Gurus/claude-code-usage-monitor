import Foundation

/**
 solid-name: DesktopSessionAgentMapperFactory
 solid-category: factory
 solid-description: Builds the desktop session agent mapper with a stable pseudo process id generator whose range sits below the Codex range.
 */
struct DesktopSessionAgentMapperFactory {
    private let pidOffset = 1_000_000

    func makeMapper(transcripts: ClaudeTranscriptServices) -> DesktopSessionAgentMapping {
        DesktopSessionAgentMapper(
            usageReader: DesktopSessionUsageReader(
                usageParser: transcripts.sessions,
                subagentCosts: transcripts.subagentCosts,
                projects: transcripts.projects
            ),
            models: ClaudeModelAdapter(),
            // 17. creaing syntheticPID
            pidGenerator: DJB2SyntheticPIDGenerator(offset: pidOffset)
        )
    }
}
