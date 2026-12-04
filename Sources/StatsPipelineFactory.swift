import Foundation

/**
 solid-name: StatsPipelineFactory
 solid-category: factory
 solid-description: Creates the stats pipeline object graph from the file resolver and aggregator to the page data source.
 */
struct StatsPipelineFactory {
    @MainActor
    func makePageDataSource(accounts: [Account]) -> StatsPageDataSource {
        StatsPageDataSource(
            accounts: accounts,
            pipeline: StatsReloadPipeline(
                fileResolver: makeFileResolver(),
                fileAggregator: makeFileAggregator(),
                rollupProvider: DefaultStatsRollupProvider()
            ),
            boundariesProvider: DefaultPeriodBoundariesProvider(),
            runner: ReloadTaskRunner()
        )
    }

    func makeFileResolver() -> StatsSessionFileResolver {
        let codexFactory = CodexSessionRepositoryFactory()
        return StatsSessionFileResolver(
            workingDirCollector: SessionWorkingDirCollector(fileSystem: FileManager.default),
            sessionResolver: makeSessionResolver(),
            codexRolloutStore: codexFactory.makeRolloutStore(paths: codexFactory.makeDefaultPaths())
        )
    }

    func makeSessionResolver() -> StatsSessionResolver {
        StatsSessionResolver(
            fileSystem: FileManager.default,
            pathEncoder: SessionPathEncoderAdapter(),
            directoryLocator: ClaudeTranscriptServicesFactory(fileSystem: FileManager.default).makeServices().directories,
            bareChildFileLocator: StatsBareChildFileLocatorFactory().makeLocator()
        )
    }

    func makeFileAggregator() -> StatsFileAggregator {
        StatsFileAggregator(
            claudeParser: ClaudeLogParserFactory().makeParser(),
            codexParser: CodexLogParserFactory().makeParser(includeTokenUsageMessages: true),
            fileSystem: FileManager.default,
            cache: StatsFileCache(),
            dayFormatter: DayFormatter()
        )
    }
}
