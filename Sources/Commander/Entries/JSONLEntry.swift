import Foundation

/**
 solid-name: JSONLEntry
 solid-category: model
 solid-description: Decodable view of one Claude transcript line holding its type, message, timestamp, tool result and AI title.
 */
struct JSONLEntry: Decodable {
    let type: String
    let message: JSONLMessageContent?
    let sessionId: String?
    let cwd: String?
    let slug: String?
    let timestamp: String?
    let toolUseResult: JSONLToolUseResult?
    let aiTitle: String?
    let entrypoint: String?
}
