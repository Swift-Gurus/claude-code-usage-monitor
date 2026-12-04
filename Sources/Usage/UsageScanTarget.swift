import Foundation

/**
 solid-name: UsageScanTarget
 solid-category: model
 solid-description: A usage directory to scan together with the agent source and account that own its entries.
 */
struct UsageScanTarget {
    let directory: URL
    let source: AgentSource
    let accountID: UUID
}
