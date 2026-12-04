import Foundation

/**
 solid-name: TrustPromptDetecting
 solid-category: abstraction
 solid-description: Contract for recognizing the trust this folder prompt in terminal output.
 */
protocol TrustPromptDetecting {
    func isTrustPrompt(_ output: String) -> Bool
}
