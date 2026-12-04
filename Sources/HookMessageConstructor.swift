import Foundation

/**
 solid-name: HookMessageConstructing
 solid-category: abstraction
 solid-description: Contract for constructing LogMessage objects from hook information.
 */
protocol HookMessageConstructing {
    func enrichedMessage(
        from message: LogMessage,
        priorHookData: HookToolData,
        summary: StopHookSummary,
        hookAttacher: HookAttaching
    ) -> LogMessage

    func standaloneMessage(summary: StopHookSummary, resultIndex: Int, timestamp: Date?) -> LogMessage
}

/**
 solid-name: HookMessageConstructor
 solid-category: service
 solid-description: Constructs LogMessage objects from hook information in two forms.
 */
struct HookMessageConstructor: HookMessageConstructing {
    private let completionBuilder: HookCompletionDataBuilding
    private let stopBuilder: HookStopDataBuilding
    private let hookCallFactory: HookCallFactoring
    private let messageFactory: MessageFactory

    init(
        completionBuilder: HookCompletionDataBuilding,
        stopBuilder: HookStopDataBuilding,
        hookCallFactory: HookCallFactoring,
        messageFactory: MessageFactory
    ) {
        self.completionBuilder = completionBuilder
        self.stopBuilder = stopBuilder
        self.hookCallFactory = hookCallFactory
        self.messageFactory = messageFactory
    }

    func enrichedMessage(
        from message: LogMessage,
        priorHookData: HookToolData,
        summary: StopHookSummary,
        hookAttacher: HookAttaching
    ) -> LogMessage {
        let completion = completionBuilder.completionHookData(from: priorHookData, summary: summary)
        let completionCall = hookCallFactory.make(completion, uuid: summary.uuid, suffix: "-complete")
        return hookAttacher.appendingToolCall(completionCall, to: message)
    }

    func standaloneMessage(summary: StopHookSummary, resultIndex: Int, timestamp: Date?) -> LogMessage {
        let baseUUID = summary.uuid ?? UUID().uuidString
        let calls = stopBuilder.stopHookDataList(summary: summary)
            .enumerated()
            .map { i, hookData in LogToolCall(id: "hook-\(baseUUID)-\(i)", name: "Hook", data: .hook(hookData)) }
        return messageFactory.makeSystemMessage(id: "system-\(resultIndex)", timestamp: timestamp, toolCalls: calls)
    }
}
