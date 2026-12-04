import Foundation

/**
 solid-name: SubagentParserFactory
 solid-category: factory
 solid-description: Creates the subagent, bare child and directory cost parsers from the shared transcript reading pieces.
 */
struct SubagentParserFactory {
    private let reading: TranscriptReadingFactory
    private let modelResolver: ModelResolving

    init(reading: TranscriptReadingFactory, modelResolver: ModelResolving) {
        self.reading = reading
        self.modelResolver = modelResolver
    }

    func makeBareChildParser() -> BareChildLocating {
        BareChildParser(
            files: reading.makeFileLister(),
            matcher: reading.makeBareChildMatcher(),
            summarizer: reading.makeSubagentSummarizer()
        )
    }

    func makeDirectoryCostParser() -> SubagentDirectoryCostParsing {
        SubagentDirectoryCostParser(
            files: reading.makeFileLister(),
            scanner: reading.makeScanner(),
            trackers: reading.makeTrackers(),
            costSummarizer: reading.makeCostSummarizer(),
            modelResolver: modelResolver
        )
    }

    func makeDetailParser() -> SubagentDetailParsing {
        SubagentDetailParser(
            files: reading.makeFileLister(),
            summarizer: reading.makeSubagentSummarizer()
        )
    }
}
