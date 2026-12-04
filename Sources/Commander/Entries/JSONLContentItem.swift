import Foundation

/**
 solid-name: JSONLContentItem
 solid-category: model
 solid-description: Decodable content block of a transcript message, distinguishing text, tool calls and tool results from other blocks.
 */
enum JSONLContentItem: Decodable {
    case other
    case text(String)
    case toolCall(JSONLToolCall)
    case toolResult(String)

    enum CodingKeys: String, CodingKey { case text, tool_use_id, type }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let itemType = try? c.decode(String.self, forKey: .type)
        if itemType == "tool_use" {
            self = try .toolCall(JSONLToolCall(from: decoder))
        } else if itemType == "tool_result" {
            let tid = (try? c.decode(String.self, forKey: .tool_use_id)) ?? ""
            self = .toolResult(tid)
        } else if itemType == "text" {
            let text = (try? c.decode(String.self, forKey: .text)) ?? ""
            self = .text(text)
        } else {
            self = .other
        }
    }
}
