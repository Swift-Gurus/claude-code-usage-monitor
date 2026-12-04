import Foundation

/**
 solid-name: CodexRolloutLineSummarizing
 solid-category: abstraction
 solid-description: Contract for describing a rollout line with a kind label and a one line summary.
 */
protocol CodexRolloutLineSummarizing {
    func summary(of line: CodexRolloutLine) -> CodexRolloutLineSummary
}

/**
 solid-name: CodexRolloutLineSummary
 solid-category: model
 solid-description: Pairs the kind label of a rollout line with its one line summary.
 */
struct CodexRolloutLineSummary {
    let kind: String
    let text: String
}

/**
 solid-name: CodexRolloutLineSummarizer
 solid-category: service
 solid-description: Describes session, turn, token, response and message lines of a rollout with a kind label and a one line summary.
 */
struct CodexRolloutLineSummarizer: CodexRolloutLineSummarizing {
    func summary(of line: CodexRolloutLine) -> CodexRolloutLineSummary {
        let payload = line.payload
        switch line.type {
        case "session_meta":
            return CodexRolloutLineSummary(kind: "Session", text: joined([payload?.source, payload?.cwd]))

        case "turn_context":
            return CodexRolloutLineSummary(kind: "Turn", text: joined([payload?.model, payload?.cwd]))

        case "event_msg":
            return eventSummary(of: payload)

        case "response_item":
            return CodexRolloutLineSummary(kind: "Response", text: payload?.type ?? "item")

        case "message":
            return CodexRolloutLineSummary(kind: "Message", text: payload?.role ?? "message")

        default:
            return CodexRolloutLineSummary(kind: line.type, text: "")
        }
    }

    private func eventSummary(of payload: CodexRolloutPayload?) -> CodexRolloutLineSummary {
        let nestedType = payload?.type ?? "event"
        guard nestedType == "token_count" else {
            return CodexRolloutLineSummary(kind: "Event", text: nestedType)
        }
        let totalText = (payload?.info?.totalTokenUsage?.totalTokens ?? 0).formatted(.number.notation(.compactName))
        let outputText = (payload?.info?.totalTokenUsage?.outputTokens ?? 0).formatted(.number.notation(.compactName))
        return CodexRolloutLineSummary(kind: "Tokens", text: "total \(totalText) · output \(outputText)")
    }

    private func joined(_ parts: [String?]) -> String {
        parts.compactMap(\.self).filter { !$0.isEmpty }.joined(separator: " · ")
    }
}
