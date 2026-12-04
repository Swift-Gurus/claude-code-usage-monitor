import Foundation

/**
 solid-name: RateLimitScanner
 solid-category: crud
 solid-description: Scans an account's recently modified project transcripts for rate limit events and returns the most recent one.
 */
struct RateLimitScanner: RateLimitEventLoading, @unchecked Sendable {
    private let fileSystem: FileSystemProviding
    private let transcriptParser: RateLimitTranscriptParser

    init(fileSystem: FileSystemProviding, transcriptParser: RateLimitTranscriptParser) {
        self.fileSystem = fileSystem
        self.transcriptParser = transcriptParser
    }

    /// Find the most recent rate limit event across all sessions in an account.
    func lastEvent(claudeDir: String) -> RateLimitEvent? {
        let projectsDir = URL(fileURLWithPath: claudeDir).appendingPathComponent("projects")
        guard let projectDirs = try? fileSystem.contentsOfDirectory(at: projectsDir, includingPropertiesForKeys: []) else {
            return nil
        }

        let now = Date()
        var latest: RateLimitEvent?
        for projectDir in projectDirs {
            for file in recentTranscripts(in: projectDir, now: now) {
                guard let data = try? Data(contentsOf: file),
                      let content = String(data: data, encoding: .utf8),
                      let event = transcriptParser.latestEvent(
                          in: content,
                          sessionID: file.deletingPathExtension().lastPathComponent,
                          now: now
                      )
                else { continue }
                if latest.map({ event.timestamp > $0.timestamp }) ?? true {
                    latest = event
                }
            }
        }
        return latest
    }

    /// Only check files modified in last 24h
    private func recentTranscripts(in projectDir: URL, now: Date) -> [URL] {
        guard let files = try? fileSystem.contentsOfDirectory(
            at: projectDir,
            includingPropertiesForKeys: [.contentModificationDateKey]
        ) else { return [] }

        return files.filter { file in
            guard file.pathExtension == "jsonl",
                  let attrs = try? file.resourceValues(forKeys: [.contentModificationDateKey]),
                  let mtime = attrs.contentModificationDate else { return false }
            return now.timeIntervalSince(mtime) < 86_400
        }
    }
}
