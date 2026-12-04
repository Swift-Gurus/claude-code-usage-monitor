import Foundation

/**
 solid-name: CommanderCleanupService
 solid-category: service
 solid-description: Handles maintenance tasks for Commander data by removing dead PID agent files and purging date folders older than 3
   months. Separated from data writing to isolate DevOps/maintenance concerns.
 */
struct CommanderCleanupService {
    private let fileSystem: FileSystemProviding
    private let processChecker: ProcessLivenessChecking

    init(
        fileSystem: FileSystemProviding,
        processChecker: ProcessLivenessChecking
    ) {
        self.fileSystem = fileSystem
        self.processChecker = processChecker
    }

    func cleanupDeadPIDs(in dir: URL) {
        guard let files = try? fileSystem.contentsOfDirectory(at: dir, includingPropertiesForKeys: []) else {
            return
        }
        for file in files where file.lastPathComponent.hasSuffix(".agent.json") {
            let pidStr = file.deletingPathExtension().lastPathComponent
                .replacingOccurrences(of: ".agent", with: "")
            guard let pid = Int(pidStr) else { continue }
            if !processChecker.isAlive(pid: Int32(pid)) {
                try? fileSystem.removeItem(at: file)
            }
        }
    }

    func cleanupOldData(today: String, dateFmt: DateFormatter, baseDir: URL, markerURL: URL) {
        let marker = markerURL
        if let last = try? String(contentsOf: marker, encoding: .utf8),
           last.trimmingCharacters(in: .whitespacesAndNewlines) == today {
            return
        }

        try? fileSystem.createDirectory(at: baseDir, withIntermediateDirectories: true, attributes: [:])
        try? today.write(to: marker, atomically: true, encoding: .utf8)

        guard let cutoff = Calendar.current.date(byAdding: .month, value: -3, to: Date()),
              let dirs = try? fileSystem.contentsOfDirectory(at: baseDir, includingPropertiesForKeys: [])
        else { return }

        let cutoffStr = dateFmt.string(from: cutoff)
        for dir in dirs {
            let name = dir.lastPathComponent
            guard dateFmt.date(from: name) != nil, name < cutoffStr else { continue }
            try? fileSystem.removeItem(at: dir)
        }
    }
}
