import SwiftUI

/**
 solid-name: ToolResultView
 solid-category: view-component
 solid-description: Displays tool command output results.
 */
struct ToolResultView: View {
    private let preview: ToolResultPreview

    @State private var showFull = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ToolResultHeaderView(lineCount: preview.lineCount, isTruncated: preview.isTruncated, showFull: $showFull)
            styledResultText
        }
    }

    private var styledResultText: some View {
        Text(preview.displayedText(showFull: showFull))
            .font(.system(size: 10, design: .monospaced))
            .foregroundStyle(.tertiary)
            .textSelection(.enabled)
            .padding(6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.primary.opacity(0.03), in: RoundedRectangle(cornerRadius: 4))
    }

    init(content: String) {
        preview = ToolResultPreview(content: content)
    }
}

#Preview("Short result") {
    ToolResultView(content: "Result line one\nResult line two")
        .padding()
}

#Preview("Long result (truncated)") {
    ToolResultView(content: (1 ... 40).map { "Line \($0)" }.joined(separator: "\n"))
        .padding()
}
