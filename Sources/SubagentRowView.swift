import SwiftUI

/**
 solid-name: SubagentRowView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays a subagent's metrics and resource usage information.
 */
struct SubagentRowView: View {
    let sub: SubagentInfo
    let contextBudget: SubagentContextBudget

    private var progressContextWindow: Int {
        sub.contextWindow > 0 ? sub.contextWindow : contextBudget.tokens
    }

    private var contextPct: Int {
        guard progressContextWindow > 0 else {
            return 0
        }
        return min(100, Int(Double(sub.lastInputTokens) / Double(progressContextWindow) * 100))
    }

    private var progressLabel: String {
        if sub.contextWindow > 0 {
            let millions = Double(sub.contextWindow) / 1_000_000.0
            let label = millions == Double(Int(millions))
                ? "\(Int(millions))M"
                : String(format: "%.1fM", millions)
            return "· \(label)"
        }
        return "of \(contextBudget.label)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            SubagentRowHeaderView(sub: sub)
            descriptionRows
            ContextProgressBar(
                contextPercent: contextPct,
                label: progressLabel
            )
            toolBadges
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
    }

    @ViewBuilder private var descriptionRows: some View {
        if !sub.description.isEmpty {
            Text(sub.description)
                .font(.caption).foregroundStyle(.secondary).lineLimit(1)
        }
        if !sub.subagentType.isEmpty {
            Text(sub.subagentType)
                .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
        }
    }

    @ViewBuilder private var toolBadges: some View {
        if !sub.toolCounts.isEmpty {
            ToolBadgesFlowView(toolCounts: sub.toolCounts)
        }
    }
}
