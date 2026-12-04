import SwiftUI

/**
 solid-name: ClaudeSummarySectionView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays a Claude agent's directory, duration, line changes, costs, context usage and parent tools.
 */
struct ClaudeSummarySectionView: View {
    let agent: AgentInfo
    let subagents: [SubagentInfo]
    let parentTools: [String: Int]

    var body: some View {
        let subTotal = subagents.reduce(0.0) { $0 + $1.cost }

        Grid(alignment: .leading, horizontalSpacing: 8, verticalSpacing: 4) {
            GridRow {
                AgentSummaryLeadingColumn(agent: agent, showsLines: true)
                AgentCostTotalsColumn(agentCost: agent.cost, subagentsCost: subTotal)
                    .gridColumnAlignment(.trailing)
            }

            if agent.contextPercent > 0 {
                GridRow {
                    AgentContextProgressBar(agent: agent)
                        .gridCellColumns(2)
                }
            }

            if !parentTools.isEmpty {
                GridRow {
                    ParentToolsUsedView(parentTools: parentTools)
                        .gridCellColumns(2)
                }
            }
        }
    }
}
