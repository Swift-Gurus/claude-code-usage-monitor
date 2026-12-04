import SwiftUI

/**
 solid-name: ToolBadgesFlowView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Lays out tool badges sorted by usage count in a wrapping flow limited to five lines.
 */
struct ToolBadgesFlowView: View {
    let toolCounts: [String: Int]

    var body: some View {
        let sorted = toolCounts.sorted { $0.value > $1.value }
        FlowLayout(spacing: 4, maxLines: 5) {
            ForEach(sorted, id: \.key) { tool, count in
                ToolBadgeView(tool: tool, count: count)
            }
        }
    }
}
