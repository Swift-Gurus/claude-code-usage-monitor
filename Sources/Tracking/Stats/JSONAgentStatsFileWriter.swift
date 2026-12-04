import Foundation

/**
 solid-name: JSONAgentStatsFileWriter
 solid-category: service
 solid-description: Encodes stats as JSON and atomically writes them to the pid.kind file of a usage day folder.
 */
struct JSONAgentStatsFileWriter: AgentStatsFileWriting {
    func writeStats(_ value: some Encodable, kind: AgentStatsFileKind, pid: Int, in dayDirectory: URL) {
        guard let data = try? JSONEncoder().encode(value) else {
            return
        }
        // 42. writing to file
        try? data.write(to: dayDirectory.appendingPathComponent("\(pid).\(kind.rawValue)"), options: .atomic)
    }
}
