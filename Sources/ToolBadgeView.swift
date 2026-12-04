import SwiftUI

/**
 solid-name: ToolBadgeView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays a tool name with an optional usage count.
 */
struct ToolBadgeView: View {
    let tool: String
    let count: Int

    var body: some View {
        Text(count > 1 ? "\(tool) (\(count))" : tool)
            .font(.system(size: 10))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 5)
            .padding(.vertical, 2)
            .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 4))
    }
}
