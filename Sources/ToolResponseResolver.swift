import Foundation

/**
 solid-name: ToolResponseResolving
 solid-category: abstraction
 solid-description: Contract for deciding how the user answered a tool prompt and which text that answer adds to the conversation.
 */
protocol ToolResponseResolving {
    func resolve(isError: Bool, toolUseResult: Any?, isPrompted: Bool) -> ToolResponseResolution?
}

/**
 solid-name: ToolResponseResolver
 solid-category: service
 solid-description: Decides whether a tool result is a rejection with feedback, a question answer, a plan approval or an allowed prompt.
 */
struct ToolResponseResolver: ToolResponseResolving {
    func resolve(isError: Bool, toolUseResult: Any?, isPrompted: Bool) -> ToolResponseResolution? {
        if isError {
            return rejection(from: toolUseResult)
        }
        let result = toolUseResult as? [String: Any]
        if let answers = result?["answers"] as? [String: String] {
            return ToolResponseResolution(response: .answered(answers), text: answers.values.joined(separator: ", "))
        }
        if result?["plan"] != nil {
            return ToolResponseResolution(response: .approved, text: "Plan approved")
        }
        return isPrompted ? ToolResponseResolution(response: .approved, text: "Allowed") : nil
    }

    private func rejection(from toolUseResult: Any?) -> ToolResponseResolution {
        guard let text = toolUseResult as? String, let range = text.range(of: "the user said:\n") else {
            return ToolResponseResolution(response: .rejected(feedback: ""), text: nil)
        }
        let feedback = String(text[range.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
        return ToolResponseResolution(response: .rejected(feedback: feedback), text: feedback)
    }
}
