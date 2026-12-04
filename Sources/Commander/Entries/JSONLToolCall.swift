import Foundation

/**
 solid-name: JSONLToolCall
 solid-category: model
 solid-description: Decodable tool_use block with its ID, tool name and input.
 */
struct JSONLToolCall: Decodable {
    let id: String?
    let name: String
    let input: JSONLToolInput

    /// True for the tools that change file contents (Edit, Write and MultiEdit).
    var editsFiles: Bool {
        ["Edit", "Write", "MultiEdit"].contains(name)
    }
}
