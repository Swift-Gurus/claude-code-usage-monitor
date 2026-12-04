import Foundation

/**
 solid-name: ParentToolStatsWriter
 solid-category: service
 solid-description: Counts the tools called by the parent session of an agent and writes them to its parent-tools file. The counts are cached by
   transcript modification time so unchanged transcripts are not parsed again.
 */
struct ParentToolStatsWriter: ParentToolStatsWriting {
    private let projects: ClaudeProjectLocating
    private let modificationDates: FileModificationDateReading
    private let parser: ParentToolCounting
    private let files: AgentStatsFileWriting
    private let cache: ModificationValueCache<[String: Int]>

    init(
        projects: ClaudeProjectLocating,
        modificationDates: FileModificationDateReading,
        parser: ParentToolCounting,
        files: AgentStatsFileWriting,
        cache: ModificationValueCache<[String: Int]>
    ) {
        self.projects = projects
        self.modificationDates = modificationDates
        self.parser = parser
        self.files = files
        self.cache = cache
    }

    func write(for agent: AgentInfo, in dayDirectory: URL) -> [String: Int] {
        // Parse parent session tool counts (CLI + Commander), cached by JSONL mtime
        // 47. construcing output url
        // 48. filename conention
        let transcript = projects.transcriptURL(sessionID: agent.sessionID, workingDir: agent.workingDir, projectsDir: agent.projectsDir)
        // 49. filtering what to write
        guard let modifiedAt = modificationDates.modificationDate(of: transcript) else {
            return [:]
        }
        if cache.modificationDate(for: agent.sessionID) != modifiedAt {
            let counts = parser.parseParentTools(sessionID: agent.sessionID, workingDir: agent.workingDir, projectsDir: agent.projectsDir)
            cache.store(counts, modifiedAt: modifiedAt, for: agent.sessionID)
            // 50. write to file
            if !counts.isEmpty {
                files.writeStats(counts, kind: .parentTools, pid: agent.pid, in: dayDirectory)
            }
        }
        // 52. another cache
        return cache.value(for: agent.sessionID) ?? [:]
    }
}
