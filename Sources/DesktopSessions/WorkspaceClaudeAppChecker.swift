import AppKit

/**
 solid-name: WorkspaceClaudeAppChecker
 solid-category: service
 solid-description: Checks the running applications of NSWorkspace for the Claude desktop bundle identifier, which needs the main thread and
   no subprocess.
 */
struct WorkspaceClaudeAppChecker: ClaudeAppRunningChecking {
    private let bundleIdentifier: String

    init(bundleIdentifier: String) {
        self.bundleIdentifier = bundleIdentifier
    }

    /// Use NSWorkspace to check if Claude.app is running — no subprocess needed.
    func isClaudeAppRunning() -> Bool {
        // 10. validating if the app is running, should this bundle change or differen apporoach for validating
        // this changes
        NSWorkspace.shared.runningApplications.contains { $0.bundleIdentifier == bundleIdentifier }
    }
}
