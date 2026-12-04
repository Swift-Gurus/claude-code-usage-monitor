import SwiftUI

/**
 solid-name: FileOperationDetailContent
 solid-category: view-component
 solid-description: Displays tool execution details and results with formatting appropriate to the operation type.
 */
struct FileOperationDetailContent: View {
    let data: ToolData
    let resultContent: String?

    var body: some View {
        fileEditView
        bashView
        searchView
    }

    @ViewBuilder private var fileEditView: some View {
        switch data {
        case let .edit(d):
            DiffContentView(filePath: d.filePath, oldText: d.oldString, newText: d.newString)

        case let .write(d):
            DiffContentView(filePath: d.filePath, oldText: "", newText: d.content)

        case let .read(d):
            InputAndResultView(input: d.filePath + (d.lineRange.map { " (\($0))" } ?? ""), resultContent: resultContent)

        default:
            EmptyView()
        }
    }

    @ViewBuilder private var bashView: some View {
        if case let .bash(d) = data {
            InputAndResultView(input: d.command + (d.timeout.map { " (timeout: \($0 / 1_000)s)" } ?? ""), resultContent: resultContent)
        }
    }

    @ViewBuilder private var searchView: some View {
        switch data {
        case let .grep(d):
            GrepGlobDetailView(pattern: d.pattern, path: d.path, resultContent: resultContent)

        case let .glob(d):
            GrepGlobDetailView(pattern: d.pattern, path: d.path, resultContent: resultContent)

        default:
            EmptyView()
        }
    }
}

#Preview {
    FileOperationDetailContent(data: .bash(BashToolData(command: "ls -la", description: "", timeout: nil)), resultContent: "file1\nfile2")
        .padding()
}
