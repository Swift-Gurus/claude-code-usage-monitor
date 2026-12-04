import Foundation

/**
 solid-name: CodexLogParseState
 solid-category: model
 solid-description: Groups independent message, tool-call index, and token-usage state collaborators for one Codex parse.
 */
struct CodexLogParseState {
    let messages: CodexMessageRetaining & CodexMessageReplacing
    let toolCalls: CodexToolCallMessageIndexing & CodexToolCallMessageLocating
    let tokens: CodexTokenUsageStateAccessing
    let mcpCompletions: CodexMCPCompletionTracking
}
