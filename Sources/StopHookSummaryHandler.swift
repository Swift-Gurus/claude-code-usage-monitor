import Foundation

/**
 solid-name: StopHookSummaryHandling
 solid-category: abstraction
 solid-description: Contract for processing nested tool completion summaries and integrating them into a message stream.
 */
protocol StopHookSummaryHandling {
    func handle(raw: [String: Any], timestamp: Date?, result: inout [LogMessage], hookAttacher: inout HookAttaching)
}

/**
 solid-name: StopHookSummaryHandler
 solid-category: service
 solid-description: Service that processes nested tool completion summaries and integrates them into a message stream.
 */
struct StopHookSummaryHandler: StopHookSummaryHandling {
    private let summaryBuilder: StopHookSummaryBuilding
    private let constructor: HookMessageConstructing

    init(summaryBuilder: StopHookSummaryBuilding, constructor: HookMessageConstructing) {
        self.summaryBuilder = summaryBuilder
        self.constructor = constructor
    }

    func handle(raw: [String: Any], timestamp: Date?, result: inout [LogMessage], hookAttacher: inout HookAttaching) {
        let summary = summaryBuilder.summary(from: raw)

        if let ref = hookAttacher.existingRef(for: summary.toolUseID),
           ref.toolCallIdx < result[ref.messageIdx].toolCalls.count,
           let priorHookData = result[ref.messageIdx].toolCalls[ref.toolCallIdx].data.hookData {
            result[ref.messageIdx] = constructor.enrichedMessage(
                from: result[ref.messageIdx],
                priorHookData: priorHookData,
                summary: summary,
                hookAttacher: hookAttacher
            )
            return
        }

        guard !summary.hookInfos.isEmpty else {
            return
        }
        result.append(constructor.standaloneMessage(summary: summary, resultIndex: result.count, timestamp: timestamp))
    }
}
