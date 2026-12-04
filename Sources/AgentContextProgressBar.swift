import SwiftUI

/**
 solid-name: AgentContextProgressBar
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays an agent's context usage progress with its context window label.
 */
struct AgentContextProgressBar: View {
    let agent: AgentInfo

    var body: some View {
        ContextProgressBar(
            contextPercent: agent.contextPercent,
            label: agent.contextWindowText.isEmpty ? "" : "· \(agent.contextWindowText)"
        )
    }
}
