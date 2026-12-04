import SwiftUI

/**
 solid-name: GeneralToolDetailContent
 solid-category: view-component
 solid-description: Renders detail view for non-file-operation tools.
 */
struct GeneralToolDetailContent: View {
    let data: ToolData
    let resultContent: String?

    var body: some View {
        taskAndAgentView
        webAndPlanView
        specialView
    }

    @ViewBuilder private var taskAndAgentView: some View {
        switch data {
        case let .agent(d):
            AgentDetailView(data: d)

        case let .taskCreate(d):
            TaskCreateDetailView(data: d)

        case let .todoWrite(d):
            TodoChecklistView(todos: d.todos)

        default:
            EmptyView()
        }
    }

    @ViewBuilder private var webAndPlanView: some View {
        switch data {
        case let .skill(d):
            SkillToolExpandedContent(data: d)

        case let .webSearch(d):
            MonoTextView(text: d.query)

        case let .webFetch(d):
            MonoTextView(text: d.url + (d.prompt.isEmpty ? "" : "\n\(d.prompt)"))

        case let .askUserQuestion(d):
            AskUserQuestionDetailView(data: d)

        case let .exitPlanMode(d):
            MonoTextView(text: String(d.plan.prefix(500)))

        default:
            EmptyView()
        }
    }

    @ViewBuilder private var specialView: some View {
        switch data {
        case let .hook(d):
            HookDetailView(data: d)

        case let .mcp(d):
            MCPDetailView(data: d, resultContent: resultContent)

        case let .other(raw):
            OtherToolDetailView(raw: raw, resultContent: resultContent)

        default:
            EmptyView()
        }
    }
}

#Preview {
    GeneralToolDetailContent(data: .webSearch(WebSearchToolData(query: "swift concurrency")), resultContent: nil)
        .padding()
}
