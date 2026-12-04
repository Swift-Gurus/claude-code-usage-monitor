import Foundation

/**
 solid-name: StatuslineScriptWriting
 solid-category: abstraction
 solid-description: Contract for writing the bundled statusline script into a Claude directory.
 */
protocol StatuslineScriptWriting {
    func writeScript(to scriptURL: URL, in claudeURL: URL) -> Bool
}
