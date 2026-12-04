import Foundation

public extension ToolData {
    /// Short display text for the chip label.
    var summary: String {
        switch self {
        case let .edit(d):
            d.filePath

        case let .write(d):
            d.filePath

        case let .read(d):
            d.filePath + (d.lineRange.map { " (\($0))" } ?? "")

        case let .bash(d):
            String((d.description.isEmpty ? d.command.trimmingCharacters(in: .whitespacesAndNewlines) : d.description).prefix(80))

        case let .grep(d):
            d.pattern

        case let .glob(d):
            d.pattern

        case let .agent(d):
            String(d.description.prefix(80))

        case let .taskCreate(d):
            d.subject

        case let .taskUpdate(d):
            "#\(d.taskId) → \(d.status)"

        case let .todoWrite(d):
            "\(d.todos.count) items"

        case let .skill(d):
            d.name

        case let .webSearch(d):
            d.query

        case let .webFetch(d):
            d.url

        case let .askUserQuestion(d):
            d.questions.first?.question ?? "Question"

        case .exitPlanMode:
            "Plan ready for review"

        case let .hook(d):
            d.chipSummary

        case let .mcp(d):
            "\(d.serverName) · \(d.toolName)"

        case let .other(raw):
            raw.min { $0.key < $1.key }.map { String($0.value.prefix(80)) } ?? ""
        }
    }
}
