import Foundation

/**
 solid-name: CodexMCPResult
 solid-category: model
 solid-description: Represents content blocks and error status returned by a Codex MCP invocation.
 */
struct CodexMCPResult: Decodable {
    let content: DefaultingList<CodexMessageContent>
    let isError: CodexErrorFlag
}
