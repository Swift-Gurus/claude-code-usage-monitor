import Foundation

/**
 solid-name: AgentIdleEvaluating
 solid-category: abstraction
 solid-description: Contract for recalculating the idle state of agents.
 */
protocol AgentIdleEvaluating {
    func reevaluate(_ agents: [AgentInfo]) -> [AgentInfo]
}
