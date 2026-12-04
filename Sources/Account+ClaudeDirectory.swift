import Foundation

public extension Account {
    /// Names the account after the folder that holds the `.claude` directory, or after the directory itself when it is not `.claude`.
    init(claudeDirectory url: URL) {
        // 6. extracting name,
        // 9. name extraction
        let name = url.lastPathComponent == ".claude"
            ? url.deletingLastPathComponent().lastPathComponent
            : url.lastPathComponent
        self.init(name: name, claudeDir: url.path)
    }
}
