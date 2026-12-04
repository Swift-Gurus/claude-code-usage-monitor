import Foundation

/**
 solid-name: SessionParserFactory
 solid-category: factory
 solid-description: Creates the parsers that read a parent session transcript, covering usage, subagent meta and tool counts.
 */
struct SessionParserFactory {
    private let reading: TranscriptReadingFactory
    private let modelResolver: ModelResolving
    private let projects: ClaudeProjectLocating

    init(reading: TranscriptReadingFactory, modelResolver: ModelResolving, projects: ClaudeProjectLocating) {
        self.reading = reading
        self.modelResolver = modelResolver
        self.projects = projects
    }

    func makeSessionParser(subagentCosts: SessionSubagentCostParsing) -> JSONLSessionParsing {
        SessionUsageParser(
            scanner: reading.makeScanner(),
            trackers: reading.makeTrackers(),
            modelResolver: modelResolver,
            costCalculator: reading.makeCostCalculator(),
            subagentCosts: subagentCosts
        )
    }

    func makeMetaParser() -> SubagentMetaParsing {
        SubagentMetaParser(
            projects: projects,
            lineReader: JSONLRawLineReader(),
            callIndexer: AgentCallIndexer(),
            agentIDs: AgentIDExtractor()
        )
    }

    func makeParentToolParser() -> ParentToolCounting {
        ParentToolCountParser(
            projects: projects,
            scanner: reading.makeScanner(),
            trackers: reading.makeTrackers()
        )
    }
}
