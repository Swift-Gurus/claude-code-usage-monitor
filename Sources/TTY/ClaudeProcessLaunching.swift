import Foundation

/**
 solid-name: ClaudeProcessLaunching
 solid-category: abstraction
 solid-description: Contract for starting a Claude process attached to a pseudo terminal channel, or nothing when it cannot start.
 */
protocol ClaudeProcessLaunching {
    func launch(arguments: [String], workingDir: String, channel: PTYChannel) -> Process?
}
