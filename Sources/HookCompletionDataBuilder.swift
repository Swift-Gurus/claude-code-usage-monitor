/**
 solid-name: HookCompletionDataBuilding
 solid-category: abstraction
 solid-description: Contract for completing a started hook chip with the duration and error of a stop hook summary.
 */
protocol HookCompletionDataBuilding {
    func completionHookData(from prior: HookToolData, summary: StopHookSummary) -> HookToolData
}

/**
 solid-name: HookCompletionDataBuilder
 solid-category: service
 solid-description: Completes a started hook chip with the first reported duration and the first reported error.
 */
struct HookCompletionDataBuilder: HookCompletionDataBuilding {
    func completionHookData(from prior: HookToolData, summary: StopHookSummary) -> HookToolData {
        let firstError = summary.hookErrors.first
        return HookToolData(
            hookEvent: prior.hookEvent,
            hookName: prior.hookName,
            command: prior.command,
            toolUseID: prior.toolUseID,
            durationMs: summary.hookInfos.first?["durationMs"] as? Int,
            errorMessage: firstError,
            context: prior.context,
            stdout: prior.stdout,
            stderr: prior.stderr,
            exitCode: prior.exitCode,
            status: firstError != nil ? .blockingError : .success
        )
    }
}
