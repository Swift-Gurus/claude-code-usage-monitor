import Foundation

extension ClaudeModel {
    /// Share of the context window (0 to 100) filled by the given input token count.
    func contextPercent(inputTokens: Int) -> Int {
        contextWindowSize > 0
            ? min(100, Int(Double(inputTokens) / Double(contextWindowSize) * 100))
            : 0
    }
}
