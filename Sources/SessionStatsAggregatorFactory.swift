import Foundation

/**
 solid-name: SessionStatsAggregatorFactory
 solid-category: factory
 solid-description: Builds session stats aggregators over parsed log messages with the message stats recorder and a day formatter.
 */
struct SessionStatsAggregatorFactory {
    func makeAggregator(messages: [LogMessage]) -> SessionStatsAggregator {
        makeAggregator(messages: messages, dayFormatter: DayFormatter())
    }

    func makeAggregator(messages: [LogMessage], dayFormatter: DayFormatting) -> SessionStatsAggregator {
        SessionStatsAggregator(messages: messages, dayFormatter: dayFormatter, recorder: SessionMessageStatsRecorder())
    }
}
