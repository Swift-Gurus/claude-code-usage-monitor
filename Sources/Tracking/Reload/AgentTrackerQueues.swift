import Foundation

/**
 solid-name: AgentTrackerQueues
 solid-category: model
 solid-description: The serial queues of the agent tracker. The reload queue runs file, ps and transcript work, and the stats queue keeps
   subagent scans from running concurrently.
 */
struct AgentTrackerQueues {
    let reload: DispatchQueue
    let stats: DispatchQueue
}
