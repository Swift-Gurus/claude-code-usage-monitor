/**
 solid-name: StopHookSummaryBuilding
 solid-category: abstraction
 solid-description: Contract for reading a stop hook summary out of a raw transcript line.
 */
protocol StopHookSummaryBuilding {
    func summary(from raw: [String: Any]) -> StopHookSummary
}

/**
 solid-name: StopHookSummaryBuilder
 solid-category: service
 solid-description: Reads the tool use identifier, hooks, errors and entry identifier of a stop hook summary line, defaulting missing values.
 */
struct StopHookSummaryBuilder: StopHookSummaryBuilding {
    func summary(from raw: [String: Any]) -> StopHookSummary {
        StopHookSummary(
            toolUseID: raw["toolUseID"] as? String ?? "",
            hookInfos: raw["hookInfos"] as? [[String: Any]] ?? [],
            hookErrors: raw["hookErrors"] as? [String] ?? [],
            uuid: raw["uuid"] as? String
        )
    }
}
