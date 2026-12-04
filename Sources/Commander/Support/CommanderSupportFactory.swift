import Foundation

/**
 solid-name: CommanderSupportFactory
 solid-category: factory
 solid-description: Builds the CommanderSupport object graph, wiring cleanup, active session writing and the JSONL fallback around the
   Claude transcript services and a session finder.
 */
public struct CommanderSupportFactory {
    public init() {}

    public func makeDefault() -> CommanderSupport {
        let services = makeServices()
        return make(services: services, sessionFinder: makeSessionFinder(projects: services.projects))
    }

    func make(sessionFinder: SessionFinding) -> CommanderSupport {
        make(services: makeServices(), sessionFinder: sessionFinder)
    }

    private func make(services: ClaudeTranscriptServices, sessionFinder: SessionFinding) -> CommanderSupport {
        let fileSystem = FileManager.default
        let fileWriter = CommanderSessionFileWriter(
            fileSystem: fileSystem,
            modelResolver: ClaudeModelAdapter(),
            encoder: JSONEncoder()
        )
        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "yyyy-MM-dd"
        return CommanderSupport(
            fileSystem: fileSystem,
            cleanup: CommanderCleanupService(fileSystem: fileSystem, processChecker: POSIXProcessChecker()),
            dataWriter: CommanderDataWriter(
                sessionFinder: sessionFinder,
                jsonlParser: services.sessions,
                fileWriter: fileWriter
            ),
            fallbackWriter: JSONLFallbackWriter(
                transcripts: RecentChangedTranscriptFinder(fileSystem: fileSystem, mtimeCache: JSONLMtimeCache()),
                jsonlParser: services.sessions,
                fileWriter: fileWriter,
                workingDirs: FirstLineWorkingDirReader()
            ),
            dayFormatter: dayFormatter
        )
    }

    private func makeServices() -> ClaudeTranscriptServices {
        ClaudeTranscriptServicesFactory(fileSystem: FileManager.default).makeServices()
    }

    private func makeSessionFinder(projects: ClaudeProjectLocating) -> SessionFinding {
        let runner = ProcessOutputRunner()
        let lsofParser = LsofOutputParser()
        let scanner = ActiveSessionScanner(
            processes: CommanderProcessFinder(runner: runner, lsofParser: lsofParser),
            openFiles: OpenJSONLFileFinder(runner: runner, lsofParser: lsofParser),
            recentFiles: MostRecentJSONLFinder(fileSystem: FileManager.default),
            projects: projects
        )
        return CachedSessionFinder(finder: scanner, lifetime: 2)
    }
}
