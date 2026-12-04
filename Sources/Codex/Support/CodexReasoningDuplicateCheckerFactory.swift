import Foundation

/**
 solid-name: CodexReasoningDuplicateCheckerFactory
 solid-category: factory
 solid-description: Creates the reasoning duplicate checker with the standard one second timestamp tolerance.
 */
struct CodexReasoningDuplicateCheckerFactory {
    private let timestampTolerance: TimeInterval = 1

    func makeChecker(textNormalizer: OptionalTextNormalizing) -> CodexReasoningDuplicateChecking {
        CodexReasoningDuplicateChecker(
            textNormalizer: textNormalizer,
            timestampTolerance: timestampTolerance
        )
    }
}
