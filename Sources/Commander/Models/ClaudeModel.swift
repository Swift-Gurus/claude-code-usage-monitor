import Foundation

/**
 solid-name: ClaudeModel
 solid-category: model
 solid-description: Single source of truth for model metadata. Declares the known models and their display names. Matching, pricing and
   context window live in extensions. To add a new model add a case and fill in every extension.
 */
public enum ClaudeModel: CaseIterable {
    case haiku4_5
    case opus4_5
    case opus4_6
    case opus4_7
    case sonnet4
    case sonnet4_5
    case sonnet4_6

    /// Explicit declaration order: `from(modelID:)` returns the first match, so newer and more specific
    /// models must be tried before their older or shorter-named siblings.
    public static var allCases: [Self] {
        [.opus4_7, .opus4_6, .opus4_5, .sonnet4_6, .sonnet4_5, .sonnet4, .haiku4_5]
    }

    public var displayName: String {
        switch self {
        case .opus4_7:
            "Opus 4.7"

        case .opus4_6:
            "Opus 4.6"

        case .opus4_5:
            "Opus 4.5"

        case .sonnet4_6:
            "Sonnet 4.6"

        case .sonnet4_5:
            "Sonnet 4.5"

        case .sonnet4:
            "Sonnet 4"

        case .haiku4_5:
            "Haiku 4.5"
        }
    }
}
