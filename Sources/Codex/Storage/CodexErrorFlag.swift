import Foundation

/**
 solid-name: CodexErrorFlag
 solid-category: model
 solid-description: Reads the isError flag of a Codex MCP result as an outcome, where an error means failed and no flag means unknown.
 */
struct CodexErrorFlag: Decodable {
    let outcome: CodexOutcome

    init(outcome: CodexOutcome) {
        self.outcome = outcome
    }

    init(isError: Bool) {
        self.init(outcome: CodexOutcome(success: !isError))
    }

    init(from decoder: Decoder) throws {
        try self.init(isError: decoder.singleValueContainer().decode(Bool.self))
    }
}
