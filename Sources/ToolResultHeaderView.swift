import SwiftUI

/**
 solid-name: ToolResultHeaderView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays the Result label with a collapse or expand toggle when the output is truncated.
 */
struct ToolResultHeaderView: View {
    let lineCount: Int
    let isTruncated: Bool
    @Binding var showFull: Bool

    var body: some View {
        HStack(spacing: 4) {
            Text("Result")
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.tertiary)
            if isTruncated {
                toggleButton
            }
        }
    }

    private var toggleButton: some View {
        Button { showFull.toggle() } label: {
            Text(showFull ? "collapse" : "\(lineCount) lines")
                .font(.system(size: 9))
                .foregroundStyle(.blue.opacity(0.7))
        }
        .buttonStyle(.plain)
    }
}
