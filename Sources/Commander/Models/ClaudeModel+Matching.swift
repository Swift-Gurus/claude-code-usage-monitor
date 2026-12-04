import Foundation

public extension ClaudeModel {
    /// Substring(s) to match in raw model ID (e.g. "claude-opus-4-7")
    /// or display name (e.g. "Opus 4.7 (1M context)").
    var idPatterns: [String] {
        switch self {
        case .opus4_7:
            ["opus-4-7", "Opus 4.7"]

        case .opus4_6:
            ["opus-4-6", "Opus 4.6"]

        case .opus4_5:
            ["opus-4-5", "opus-4.5", "Opus 4.5"]

        case .sonnet4_6:
            ["sonnet-4-6", "Sonnet 4.6"]

        case .sonnet4_5:
            ["sonnet-4-5", "Sonnet 4.5"]

        case .sonnet4:
            ["sonnet-4-", "sonnet-4[", "Sonnet 4 "]

        case .haiku4_5:
            ["haiku-4-5", "Haiku 4.5"]
        }
    }

    /// Match a raw model ID string (e.g. "claude-opus-4-6") to a known model.
    static func from(modelID: String) -> Self {
        for model in allCases where model.idPatterns.contains(where: { modelID.contains($0) }) {
            return model
        }
        if modelID.contains("opus") {
            return .opus4_6
        }
        if modelID.contains("haiku") {
            return .haiku4_5
        }
        return .sonnet4_6
    }

    static func displayName(for modelID: String) -> String {
        if modelID.isEmpty {
            return "Claude"
        }
        return from(modelID: modelID).displayName
    }
}
