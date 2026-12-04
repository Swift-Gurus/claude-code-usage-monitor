import Foundation

/**
 solid-name: AgentStatsWriterFactory
 solid-category: factory
 solid-description: Builds the agent stats writer with its subagent and parent tool writers, their modification caches and the real file system.
 */
struct AgentStatsWriterFactory {
    func makeWriter(transcripts: ClaudeTranscriptServices) -> AgentStatsWriting {
        let fileSystem = FileManager.default
        let dayDirectories = UsageDayDirectoryResolver()
        let files = JSONAgentStatsFileWriter()
        let subagents = SubagentStatsWriter(
            probe: SubagentActivityProbe(
                projects: transcripts.projects,
                directories: transcripts.directories,
                latestModification: DirectoryLatestModificationFinder(fileSystem: fileSystem)
            ),
            bareChildren: transcripts.bareChildren,
            aggregator: SubagentStatsAggregator(directoryCosts: transcripts.directoryCosts),
            detailCollector: SubagentDetailCollector(metaParser: transcripts.subagentMeta, detailParser: transcripts.subagentDetails),
            dayDirectories: dayDirectories,
            files: files,
            cache: ModificationValueCache()
        )
        let parentTools = ParentToolStatsWriter(
            projects: transcripts.projects,
            modificationDates: FileSystemModificationDateReader(fileSystem: fileSystem),
            parser: transcripts.parentTools,
            files: files,
            cache: ModificationValueCache()
        )
        return AgentStatsWriter(subagents: subagents, parentTools: parentTools)
    }
}
