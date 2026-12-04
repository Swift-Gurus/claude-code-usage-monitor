import Foundation

/**
 solid-name: UsageAgentFileLocator
 solid-category: service
 solid-description: Lists the .agent.json files in the day folders of an account for the configured agent sources.
 */
struct UsageAgentFileLocator: AgentFileLocating {
    private let fileSystem: FileSystemProviding
    private let directories: AgentDayDirectoryResolving
    private let sources: [AgentSource]
    private let suffix = ".agent.json"

    init(fileSystem: FileSystemProviding, directories: AgentDayDirectoryResolving, sources: [AgentSource]) {
        self.fileSystem = fileSystem
        self.directories = directories
        self.sources = sources
    }

    func agentFiles(for account: Account, day: String) -> [LocatedAgentFile] {
        // Read .agent.json from CLI (statusline) and Commander folders per account.
        // 6. Contructing urls for search, if a new location added, class need to change
        sources.flatMap { source in
            files(in: directories.dayDirectory(claudeDir: account.claudeDir, source: source, day: day))
                .map { LocatedAgentFile(url: $0, source: source) }
        }
    }

    private func files(in directory: URL?) -> [URL] {
        // 6. Reading contents, mostly because of includingPropertiesForKeys: []/ will have to change, but delegation is correct
        guard let directory,
              let files = try? fileSystem.contentsOfDirectory(at: directory, includingPropertiesForKeys: [])
        else {
            return []
        }
        // 7. Constructing decided the format, if chages to SQL database , need to change
        return files.filter { $0.lastPathComponent.hasSuffix(suffix) }
    }
}
