import Foundation

/**
 solid-name: JSONLToolInput
 solid-category: model
 solid-description: Decodable subset of tool call input fields used for line counting and tool inspection.
 */
struct JSONLToolInput: Decodable {
    let old_string: String?
    let new_string: String?
    let content: String?
    let file_path: String?
    let command: String?
    let pattern: String?
    let query: String?
    let url: String?
    let prompt: String?
}
