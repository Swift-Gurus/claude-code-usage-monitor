/**
 solid-name: StopHookSummary
 solid-category: model
 solid-description: Carries the tool use identifier, reported hooks, reported errors and entry identifier of a stop hook summary line.
 */
struct StopHookSummary {
    let toolUseID: String
    let hookInfos: [[String: Any]]
    let hookErrors: [String]
    let uuid: String?
}
