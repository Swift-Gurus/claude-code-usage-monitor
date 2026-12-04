import Foundation

/**
 solid-name: CommanderSupport
 solid-category: service
 solid-stack: [structured-concurrency]
 solid-description: Facade for Commander (pipe-mode) session support. Coordinates cleanup of dead PIDs and old data with discovery and
   writing of active session data. Delegates to CommanderCleanupService, CommanderDataWriter and JSONLFallbackWriter subsystems.
 */
public final class CommanderSupport {
    private let fileSystem: FileSystemProviding
    private let cleanup: CommanderCleanupService
    private let dataWriter: CommanderDataWriter
    private let fallbackWriter: JSONLFallbackWriter
    private let dayFormatter: DateFormatter

    public var baseDir: URL {
        fileSystem.homeDirectoryForCurrentUser
            .appendingPathComponent(".claude/usage/commander")
    }

    init(
        fileSystem: FileSystemProviding,
        cleanup: CommanderCleanupService,
        dataWriter: CommanderDataWriter,
        fallbackWriter: JSONLFallbackWriter,
        dayFormatter: DateFormatter
    ) {
        self.fileSystem = fileSystem
        self.cleanup = cleanup
        self.dataWriter = dataWriter
        self.fallbackWriter = fallbackWriter
        self.dayFormatter = dayFormatter
    }

    public func refreshFiles(accounts: [Account] = [.default]) {
        let todayStr = dayFormatter.string(from: Date())
        for account in accounts {
            refreshFiles(of: account, todayStr: todayStr)
        }
    }

    private func refreshFiles(of account: Account, todayStr: String) {
        let commanderDir = account.commanderDir
        let todayDir = commanderDir.appendingPathComponent(todayStr)
        let markerURL = commanderDir.appendingPathComponent(".last_cleanup")
        cleanup.cleanupDeadPIDs(in: todayDir)
        cleanup.cleanupOldData(today: todayStr, dateFmt: dayFormatter, baseDir: commanderDir, markerURL: markerURL)
        dataWriter.writeAgentData(in: todayDir, projectsDir: account.projectsDir)

        let cliTodayDir = account.usageDir.appendingPathComponent(todayStr)
        let cliDatFiles = (try? fileSystem.contentsOfDirectory(at: cliTodayDir, includingPropertiesForKeys: []))?
            .filter { $0.pathExtension == "dat" } ?? []
        if cliDatFiles.isEmpty {
            fallbackWriter.writeJSONLBasedData(account: account, todayStr: todayStr)
        }
    }
}
