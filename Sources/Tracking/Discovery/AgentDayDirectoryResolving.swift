import Foundation

/**
 solid-name: AgentDayDirectoryResolving
 solid-category: abstraction
 solid-description: Contract for resolving the usage day folder that holds the files of agents of one source, or nothing when the source writes none.
 */
protocol AgentDayDirectoryResolving {
    func dayDirectory(claudeDir: String, source: AgentSource, day: String) -> URL?
}
