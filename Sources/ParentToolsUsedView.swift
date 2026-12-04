import SwiftUI

/**
 solid-name: ParentToolsUsedView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays the tools a parent agent used as a titled flow of badges.
 */
struct ParentToolsUsedView: View {
    let parentTools: [String: Int]

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Tools Used").font(.subheadline).fontWeight(.medium)
            ToolBadgesFlowView(toolCounts: parentTools)
        }
    }
}
