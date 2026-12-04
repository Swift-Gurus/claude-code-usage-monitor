import Foundation

/**
 solid-name: JSONLUsage
 solid-category: model
 solid-description: Decodable token usage counters of an assistant message.
 */
struct JSONLUsage: Decodable {
    let input_tokens: Int?
    let output_tokens: Int?
    let cache_creation_input_tokens: Int?
    let cache_read_input_tokens: Int?
}
