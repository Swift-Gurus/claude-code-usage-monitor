/**
 solid-name: ToolResultPreview
 solid-category: model
 solid-description: Splits tool output into lines and decides which text is shown while it is collapsed or expanded.
 */
struct ToolResultPreview {
    let content: String
    let lineCount: Int
    let isTruncated: Bool
    private let preview: String

    init(content: String) {
        let previewLineCount = 20
        self.content = content
        let splitLines = content.components(separatedBy: "\n")
        lineCount = splitLines.count
        isTruncated = splitLines.count > previewLineCount
        preview = splitLines.prefix(previewLineCount).joined(separator: "\n")
    }

    func displayedText(showFull: Bool) -> String {
        showFull || !isTruncated ? content : preview + "\n..."
    }
}
