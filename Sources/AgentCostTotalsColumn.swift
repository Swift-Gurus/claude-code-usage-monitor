import SwiftUI

/**
 solid-name: AgentCostTotalsColumn
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays an agent's total cost next to the combined cost of its subagents when present.
 */
struct AgentCostTotalsColumn: View {
    let agentCost: Double
    let subagentsCost: Double

    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            VStack(alignment: .trailing, spacing: 4) {
                Text("Total").font(.caption2).foregroundStyle(.tertiary)
                if subagentsCost > 0 {
                    Text("Subagents").font(.caption2).foregroundStyle(.tertiary)
                }
            }
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "$%.2f", agentCost))
                    .font(.caption).fontWeight(.semibold).foregroundStyle(.orange)
                if subagentsCost > 0 {
                    Text(String(format: "$%.2f", subagentsCost))
                        .font(.caption2).foregroundStyle(.tertiary)
                }
            }
        }
    }
}
