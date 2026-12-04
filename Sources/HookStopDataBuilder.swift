/**
 solid-name: HookStopDataBuilding
 solid-category: abstraction
 solid-description: Contract for building one stop hook chip per hook reported by a stop hook summary.
 */
protocol HookStopDataBuilding {
    func stopHookDataList(summary: StopHookSummary) -> [HookToolData]
}

/**
 solid-name: HookStopDataBuilder
 solid-category: service
 solid-description: Builds one stop hook chip per reported hook, pairing each hook with the error at the same position.
 */
struct HookStopDataBuilder: HookStopDataBuilding {
    func stopHookDataList(summary: StopHookSummary) -> [HookToolData] {
        summary.hookInfos.enumerated().map { index, info in
            let error = index < summary.hookErrors.count ? summary.hookErrors[index] : nil
            return HookToolData(
                hookEvent: "Stop",
                hookName: "Stop",
                command: info["command"] as? String ?? "",
                toolUseID: summary.toolUseID,
                durationMs: info["durationMs"] as? Int,
                errorMessage: error,
                context: nil,
                stdout: nil,
                stderr: nil,
                exitCode: nil,
                status: error != nil ? .blockingError : .success
            )
        }
    }
}
