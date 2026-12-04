import Foundation

/**
 solid-name: AssistantLine
 solid-category: test-fixture
 solid-description: Describes an assistant transcript line, its message ID, model, token usage, optional timestamp and content blocks.
 */
struct AssistantLine {
    let msgID: String
    var model = "claude-opus-4-6"
    var input = 0
    var output = 0
    var cacheWrite = 0
    var cacheRead = 0
    var timestamp = ""
    var content: [String] = []
}
