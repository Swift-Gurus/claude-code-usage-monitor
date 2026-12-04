import Foundation

/**
 solid-name: AgentStatsFileWriting
 solid-category: abstraction
 solid-description: Contract for persisting one kind of stats of an agent into its usage day folder.
 */
protocol AgentStatsFileWriting {
    func writeStats(_ value: some Encodable, kind: AgentStatsFileKind, pid: Int, in dayDirectory: URL)
}
