import Foundation

/**
 solid-name: CodexOutcome
 solid-category: model
 solid-description: Tells whether a Codex event reports success, failure or nothing about its outcome and renders the matching status line.
 */
enum CodexOutcome: Decodable {
    case completed
    case failed
    case unknown

    var statusLine: String? {
        switch self {
        case .completed:
            "status: completed"

        case .failed:
            "status: failed"

        case .unknown:
            nil
        }
    }

    init(success: Bool) {
        self = success ? .completed : .failed
    }

    init(from decoder: Decoder) throws {
        try self.init(success: decoder.singleValueContainer().decode(Bool.self))
    }
}
