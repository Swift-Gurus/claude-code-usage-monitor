import Foundation

/**
 solid-name: CodexRolloutPayload
 solid-category: model
 solid-description: Represents conversational, tool, status, and usage information carried by a Codex rollout event.
 */
struct CodexRolloutPayload: Decodable {
    let source: String?
    let cwd: String?
    let model: String?
    let title: String?
    let timestamp: String?
    let type: String?
    let role: String?
    let phase: String?
    let status: String?
    let info: CodexTokenInfo?
    let rateLimits: CodexRateLimitInfo?
    let content: DefaultingList<CodexMessageContent>
    let summary: DefaultingList<CodexMessageContent>
    let text: String?
    let message: String?
    let name: String?
    let namespace: String?
    let arguments: String?
    let input: String?
    let callID: String?
    let output: CodexTextContent?
    let stdout: String?
    let stderr: String?
    let aggregatedOutput: String?
    let success: CodexOutcome
    let invocation: CodexMCPInvocation?
    let duration: CodexEventDuration?
    let result: CodexMCPResultEnvelope?
}
