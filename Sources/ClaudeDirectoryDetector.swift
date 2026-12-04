import Foundation

/**
 solid-name: ClaudeDirectoryDetector
 solid-category: utility
 solid-description: Finds the .claude directories of the current user and of the other users under /Users.
 */
struct ClaudeDirectoryDetector: ClaudeDirectoryDetecting {
    private let fileManager: FileManager

    init(fileManager: FileManager) {
        self.fileManager = fileManager
    }

    /// Detect .claude directories in common locations.
    /// 34. detection of Claude dirs
    func detectClaudeDirs() -> [String] {
        var dirs: [String] = []

        // Default home directory
        let homeDir = fileManager.homeDirectoryForCurrentUser
        // 36 default path definition
        let defaultPath = homeDir.appendingPathComponent(".claude").path
        if fileManager.fileExists(atPath: defaultPath) {
            dirs.append(defaultPath)
        }

        // Check /Users/* for other user directories that have .claude
        // 37. logic of how to fin others, if new directories need to be scanned, or the layout changes
        if let users = try? fileManager.contentsOfDirectory(atPath: "/Users") {
            for user in users where user != "." && user != ".." && user != "Shared" {
                let path = "/Users/\(user)/.claude"
                if fileManager.fileExists(atPath: path), !dirs.contains(path) {
                    dirs.append(path)
                }
            }
        }

        return dirs
    }
}
