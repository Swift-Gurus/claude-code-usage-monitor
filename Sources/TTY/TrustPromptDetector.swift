import Foundation

/**
 solid-name: TrustPromptDetector
 solid-category: service
 solid-description: Recognizes the trust folder prompt by the words trust or Yes in the terminal output.
 */
struct TrustPromptDetector: TrustPromptDetecting {
    func isTrustPrompt(_ output: String) -> Bool {
        output.contains("trust") || output.contains("Yes,")
    }
}
