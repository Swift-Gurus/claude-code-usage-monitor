import Foundation

/**
 solid-name: AgentIdleEvaluatorFactory
 solid-category: factory
 solid-description: Builds the idle evaluator that uses a sixty second activity window over the real transcript files and system clock.
 */
struct AgentIdleEvaluatorFactory {
    private let activityWindow: TimeInterval = 60

    func makeEvaluator(transcripts: ClaudeTranscriptServices) -> AgentIdleEvaluating {
        let fileSystem = FileManager.default
        return AgentIdleEvaluator(
            activity: TranscriptActivityChecker(
                projects: transcripts.projects,
                modificationDates: FileSystemModificationDateReader(fileSystem: fileSystem),
                directories: transcripts.directories,
                latestModification: DirectoryLatestModificationFinder(fileSystem: fileSystem),
                window: activityWindow
            ),
            clock: SystemCurrentDateProvider(),
            window: activityWindow
        )
    }
}
