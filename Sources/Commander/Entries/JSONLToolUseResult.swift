import Foundation

/**
 solid-name: JSONLToolUseResult
 solid-category: model
 solid-description: Decodable tool result that carries the structured patch and counts added and removed diff lines.
 */
struct JSONLToolUseResult: Decodable {
    enum CodingKeys: String, CodingKey { case structuredPatch }

    let structuredPatch: [JSONLPatchHunk]

    /// Count `+`/`-` prefixed lines across all hunks (git --stat semantics).
    var addedRemoved: (added: Int, removed: Int) {
        var added = 0, removed = 0
        for hunk in structuredPatch {
            for line in hunk.lines {
                if line.hasPrefix("+") {
                    added += 1
                } else if line.hasPrefix("-") {
                    removed += 1
                }
            }
        }
        return (added, removed)
    }

    init(from decoder: Decoder) {
        let c = try? decoder.container(keyedBy: CodingKeys.self)
        structuredPatch = (try? c?.decode([JSONLPatchHunk].self, forKey: .structuredPatch)) ?? []
    }
}
