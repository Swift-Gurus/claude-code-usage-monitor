import Foundation

/**
 solid-name: AgentReloadPipeline
 solid-category: model
 solid-description: Groups the three steps of an agent reload, snapshotting main thread state, loading the agent list and writing agent stats.
 */
struct AgentReloadPipeline {
    let requests: AgentReloadRequestMaking
    let loader: AgentListLoading
    let stats: AgentStatsWriting
}
