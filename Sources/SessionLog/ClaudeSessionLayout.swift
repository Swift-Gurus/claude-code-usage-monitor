import Foundation

/**
 solid-name: ClaudeSessionLayout
 solid-category: model
 solid-description: Locations derived from a Claude session file stored as claudeDir/projects/encoded-cwd/session.jsonl.
 */
struct ClaudeSessionLayout {
    let projectDirName: String
    let sessionID: String
    let claudeDir: String

    init?(file: URL) {
        let projectDir = file.deletingLastPathComponent()
        let projectsDir = projectDir.deletingLastPathComponent()
        guard projectsDir.lastPathComponent == "projects" else {
            return nil
        }
        projectDirName = projectDir.lastPathComponent
        sessionID = file.deletingPathExtension().lastPathComponent
        claudeDir = projectsDir.deletingLastPathComponent().path
    }
}
