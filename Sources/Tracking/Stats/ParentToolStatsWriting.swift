import Foundation

/**
 solid-name: ParentToolStatsWriting
 solid-category: abstraction
 solid-description: Contract for writing the tool counts of an agent parent session, returning the counts to publish, which are empty when
   there is nothing to publish.
 */
protocol ParentToolStatsWriting {
    func write(for agent: AgentInfo, in dayDirectory: URL) -> [String: Int]
}
