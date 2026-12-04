import Foundation

/**
 solid-name: CodexTextContent
 solid-category: model
 solid-description: Represents Codex text output encoded as a string or a sequence of content blocks.
 */
enum CodexTextContent: Decodable {
    case blocks([CodexMessageContent])
    case text(String)

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let value = try? container.decode(String.self) {
            self = .text(value)
        } else {
            self = try .blocks(container.decode([CodexMessageContent].self))
        }
    }
}
