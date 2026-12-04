import Foundation

/**
 solid-name: SessionFileWriting
 solid-category: abstraction
 solid-description: Contract for persisting a session's usage into the .dat and .agent.json files that feed UsageData and AgentTracker.
 */
protocol SessionFileWriting {
    func writeSessionFiles(pid: Int, usage: SessionUsage, todayDir: URL)
}

/**
 solid-name: CommanderSessionFileWriter
 solid-category: service
 solid-description: Writes the {pid}.dat and {pid}.agent.json files of a session into a day directory.
 */
struct CommanderSessionFileWriter: SessionFileWriting {
    private let fileSystem: FileSystemProviding
    private let modelResolver: ModelResolving
    private let encoder: JSONEncoder

    init(fileSystem: FileSystemProviding, modelResolver: ModelResolving, encoder: JSONEncoder) {
        self.fileSystem = fileSystem
        self.modelResolver = modelResolver
        self.encoder = encoder
    }

    func writeSessionFiles(pid: Int, usage: SessionUsage, todayDir: URL) {
        try? fileSystem.createDirectory(at: todayDir, withIntermediateDirectories: true, attributes: [:])

        let datContent = "\(usage.costUSD) \(usage.linesAdded) \(usage.linesRemoved) \(usage.displayModel)\n"
        try? datContent.write(
            to: todayDir.appendingPathComponent("\(pid).dat"),
            atomically: true,
            encoding: .utf8
        )

        let durationMs = usage.lastUpdatedAt.timeIntervalSince(usage.startedAt) * 1_000
        let resolved = modelResolver.resolve(modelID: usage.model)
        let agentData = AgentFileData(
            pid: pid,
            model: usage.displayModel,
            agentName: usage.agentName,
            contextPercent: usage.contextPercent,
            contextWindow: resolved.contextWindowSize,
            cost: usage.costUSD,
            linesAdded: usage.linesAdded,
            linesRemoved: usage.linesRemoved,
            workingDir: usage.workingDir,
            sessionID: usage.sessionID,
            durationMs: durationMs,
            apiDurationMs: 0,
            updatedAt: usage.lastUpdatedAt.timeIntervalSince1970
        )
        if let data = try? encoder.encode(agentData) {
            try? data.write(
                to: todayDir.appendingPathComponent("\(pid).agent.json"),
                options: .atomic
            )
        }
    }
}
