import Foundation

/**
 solid-name: LogURLResolverFactory
 solid-category: factory
 solid-description: Creates the log URL resolver with the project locator, subagent locator, Codex rollout resolver and recent file finder.
 */
struct LogURLResolverFactory {
    func makeResolver() -> LogURLResolver {
        let services = ClaudeTranscriptServicesFactory(fileSystem: FileManager.default).makeServices()
        return LogURLResolver(
            projects: services.projects,
            subagentLocator: SubagentLogURLLocator(
                projects: services.projects,
                fileSystem: FileManager.default,
                directoryLocator: services.directories
            ),
            codexResolver: CodexLogURLResolver(inspectorMaker: CodexSessionRepositoryFactory()),
            recentFinder: MostRecentJSONLFinder(fileSystem: FileManager.default)
        )
    }
}
