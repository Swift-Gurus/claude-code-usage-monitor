import Foundation

/**
 solid-name: JSONLPatchHunk
 solid-category: model
 solid-description: Decodable hunk of a structured patch holding its diff lines, which are empty when the hunk has none.
 */
struct JSONLPatchHunk: Decodable {
    let lines: DefaultingList<String>
}
