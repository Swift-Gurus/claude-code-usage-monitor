import SwiftUI

/**
 solid-name: AgentSummaryLeadingColumn
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays an agent's short directory and duration with optional added and removed line counts.
 */
struct AgentSummaryLeadingColumn: View {
    let agent: AgentInfo
    let showsLines: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(agent.shortDir).font(.caption).foregroundStyle(.secondary)
            Text(agent.durationText).font(.caption2).foregroundStyle(.tertiary)
            if showsLines {
                HStack(spacing: 6) {
                    Text("+\(agent.linesAdded.formatted(.number.notation(.compactName)))")
                        .font(.caption2).foregroundStyle(.green)
                    Text("-\(agent.linesRemoved.formatted(.number.notation(.compactName)))")
                        .font(.caption2).foregroundStyle(.red)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
