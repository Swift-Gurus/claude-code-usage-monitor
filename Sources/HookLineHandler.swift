import Foundation

/**
 solid-name: HookLineHandling
 solid-category: abstraction
 solid-description: Contract for processing hook-shaped log lines and indicating whether they were successfully handled.
 */
protocol HookLineHandling {
    mutating func handle(
        type: String,
        raw: [String: Any],
        timestamp: Date?,
        result: inout [LogMessage],
        assistantIdxByToolUseID: ToolUseIndexing
    ) -> Bool
}

/**
 solid-name: HookLineHandler
 solid-category: service
 solid-description: Orchestrates the handling of hook-shaped log lines.
 */
struct HookLineHandler: HookLineHandling {
    private let recognizer: HookLineRecognizing
    private let dataBuilder: HookLineDataBuilding
    private let hookCallFactory: HookCallFactoring
    private let stopHookSummaryHandler: StopHookSummaryHandling
    private var hookAttacher: HookAttaching

    init(
        recognizer: HookLineRecognizing,
        dataBuilder: HookLineDataBuilding,
        hookCallFactory: HookCallFactoring,
        stopHookSummaryHandler: StopHookSummaryHandling,
        hookAttacher: HookAttaching
    ) {
        self.recognizer = recognizer
        self.dataBuilder = dataBuilder
        self.hookCallFactory = hookCallFactory
        self.stopHookSummaryHandler = stopHookSummaryHandler
        self.hookAttacher = hookAttacher
    }

    mutating func handle(
        type: String,
        raw: [String: Any],
        timestamp: Date?,
        result: inout [LogMessage],
        assistantIdxByToolUseID: ToolUseIndexing
    ) -> Bool {
        guard let kind = recognizer.recognize(type: type, raw: raw) else {
            return false
        }
        if case .stopHookSummary = kind {
            stopHookSummaryHandler.handle(raw: raw, timestamp: timestamp, result: &result, hookAttacher: &hookAttacher)
        } else if let hookData = dataBuilder.hookData(for: kind, raw: raw) {
            let hookCall = hookCallFactory.make(hookData, uuid: raw["uuid"] as? String, suffix: "")
            hookAttacher.attach(
                hookCall,
                toolUseID: hookData.toolUseID,
                timestamp: timestamp,
                into: &result,
                assistantIdxByToolUseID: assistantIdxByToolUseID
            )
        }
        return true
    }
}
