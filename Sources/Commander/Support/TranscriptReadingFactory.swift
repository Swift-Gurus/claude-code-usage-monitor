import Foundation

/**
 solid-name: TranscriptReadingFactory
 solid-category: factory
 solid-description: Creates the low level transcript reading pieces, namely the scanner,
   trackers, file lister, cost summarizer and subagent summarizer.
 */
struct TranscriptReadingFactory {
    private let fileSystem: FileSystemProviding
    private let modelResolver: ModelResolving

    init(fileSystem: FileSystemProviding, modelResolver: ModelResolving) {
        self.fileSystem = fileSystem
        self.modelResolver = modelResolver
    }

    func makeScanner() -> TranscriptScanning {
        JSONLTranscriptScanner(decoder: JSONDecoder())
    }

    func makeTrackers() -> TranscriptTrackerFactory {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return TranscriptTrackerFactory(
            lineCounter: NewlineLineCounter(),
            timestampParser: ISO8601TimestampParser(formatter: formatter)
        )
    }

    func makeFileLister() -> JSONLFileListing {
        JSONLFileLister(fileSystem: fileSystem)
    }

    func makeCostCalculator() -> UsageCostCalculating {
        PriceCalculatorAdapter()
    }

    func makeCostSummarizer() -> UsageCostSummarizing {
        UsageCostSummarizer(modelResolver: modelResolver, costCalculator: makeCostCalculator())
    }

    func makeSubagentSummarizer() -> SubagentTranscriptSummarizing {
        SubagentTranscriptSummarizer(
            scanner: makeScanner(),
            trackers: makeTrackers(),
            costSummarizer: makeCostSummarizer(),
            modelResolver: modelResolver,
            modificationDates: FileSystemModificationDateReader(fileSystem: fileSystem)
        )
    }

    func makeBareChildMatcher() -> BareChildMatching {
        let lineLimit = 30
        let prefixReader = JSONLPrefixReader(lineLimit: lineLimit, byteLimit: 4 * 1_024 * 1_024)
        return SpawnedByBareChildMatcher(
            firstUserRecords: PrefixFirstUserRecordReader(prefixReader: prefixReader, lineLimit: lineLimit)
        )
    }
}
