import Foundation

/**
 solid-name: ProjectAssociationWriter
 solid-category: service
 solid-description: Writes the project directory of an agent into its pid.project file in the usage day folder of the agent source.
 */
struct ProjectAssociationWriter: ProjectFileWriting {
    private let directories: AgentDayDirectoryResolving

    init(directories: AgentDayDirectoryResolving) {
        self.directories = directories
    }

    func writeProject(_ projectDir: String, for candidate: AgentCandidate, day: String) {
        // Persist project association so UsageData can aggregate by project historically
        // 20. constructing url for usage, if path need to change  the class changes
        guard let directory = directories.dayDirectory(claudeDir: candidate.account.claudeDir, source: candidate.source, day: day) else {
            return
        }
        let projectFile = directory.appendingPathComponent("\(candidate.json.pid).project")
        // 21. writting, if destination changes to DB or remote this changes
        try? projectDir.write(to: projectFile, atomically: true, encoding: .utf8)
    }
}
