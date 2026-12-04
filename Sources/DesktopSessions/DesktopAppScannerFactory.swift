import Foundation

/**
 solid-name: DesktopAppScannerFactory
 solid-category: factory
 solid-description: Builds the desktop session scanner for the real desktop sessions folder and the default Claude projects folder.
 */
struct DesktopAppScannerFactory {
    private let bundleIdentifier = "com.anthropic.claudefordesktop"

    func makeScanner() -> DesktopSessionScanning {
        let fileSystem = FileManager.default
        let home = fileSystem.homeDirectoryForCurrentUser
        let projects = ClaudeProjectLocator(
            defaultProjectsDir: home.appendingPathComponent(".claude/projects"),
            pathEncoder: SessionPathEncoderAdapter()
        )
        return DesktopAppScanner(
            app: WorkspaceClaudeAppChecker(bundleIdentifier: bundleIdentifier),
            locator: DesktopSessionFileLocator(
                fileSystem: fileSystem,
                // 11, providing default directory, should it change, this changes
                sessionsDirectory: home.appendingPathComponent("Library/Application Support/Claude/claude-code-sessions")
            ),
            reader: JSONObjectFileReader(),
            mapper: DesktopSessionFieldMapper(),
            transcripts: ProjectTranscriptChecker(projects: projects, fileSystem: fileSystem)
        )
    }
}
