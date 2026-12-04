import SwiftUI

/**
 solid-name: SubagentChildHeaderView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays the Subagents title with its count and the configured context budget.
 */
struct SubagentChildHeaderView: View {
    let subagents: [SubagentInfo]
    let budgetLabel: String

    var body: some View {
        HStack {
            Text("Subagents").font(.subheadline).fontWeight(.medium)
            if !subagents.isEmpty {
                Text("\(subagents.count)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.primary.opacity(0.08), in: Capsule())
            }
            Spacer()
            Text("Budget: \(budgetLabel)")
                .font(.caption2).foregroundStyle(.secondary)
        }
    }
}
