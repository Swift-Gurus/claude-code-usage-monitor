import Foundation

/**
 solid-name: UsageContribution
 solid-category: model
 solid-description: The period entry of a process together with the model history and subagent stats used to split its cost.
 */
struct UsageContribution {
    let entry: DatEntry
    let history: [ModelTransition]
    let subagents: [String: SourceModelStats]
}
