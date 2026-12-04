import Foundation

/**
 solid-name: JSONLMessageContent
 solid-category: model
 solid-description: Decodable message of a transcript line with its ID, model, token usage and content items, exposing tool calls and tool
   result IDs.
 */
struct JSONLMessageContent: Decodable {
    let id: String?
    let model: String?
    let usage: JSONLUsage?
    let content: DefaultingList<JSONLContentItem>

    var toolCalls: [JSONLToolCall] {
        content.compactMap { item in
            if case let .toolCall(call) = item {
                return call
            }
            return nil
        }
    }

    var toolResultID: String? {
        content.lazy.compactMap { item in
            if case let .toolResult(id) = item {
                return id
            }
            return nil
        }.first
    }
}
