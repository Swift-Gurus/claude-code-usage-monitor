import Foundation

/**
 solid-name: StatuslineBundledScriptWriter
 solid-category: utility
 solid-description: Copies the bundled statusline script into a Claude directory, pointing it at that directory's usage folder
   and making it executable.
 */
struct StatuslineBundledScriptWriter: StatuslineScriptWriting {
    private let bundle: Bundle
    private let fileManager: FileManager

    init(bundle: Bundle, fileManager: FileManager) {
        self.bundle = bundle
        self.fileManager = fileManager
    }

    func writeScript(to scriptURL: URL, in claudeURL: URL) -> Bool {
        guard let bundledURL = bundle.url(
            forResource: "statusline-command", withExtension: "sh"
        ) else {
            print("Bundled statusline-command.sh not found")
            return false
        }

        do {
            try fileManager.createDirectory(at: claudeURL, withIntermediateDirectories: true)
            if fileManager.fileExists(atPath: scriptURL.path) {
                try fileManager.removeItem(at: scriptURL)
            }
            // Read bundled script and replace the usage dir path
            var scriptContent = try String(contentsOf: bundledURL, encoding: .utf8)
            // Replace hardcoded $HOME/.claude/usage with the account's usage dir
            let usageDirPath = claudeURL.appendingPathComponent("usage").path
            scriptContent = scriptContent.replacingOccurrences(
                of: "$HOME/.claude/usage",
                with: usageDirPath
            )
            try scriptContent.write(toFile: scriptURL.path, atomically: true, encoding: .utf8)
            try fileManager.setAttributes([.posixPermissions: 0o755], ofItemAtPath: scriptURL.path)
            return true
        } catch {
            print("Failed to install statusline script: \(error)")
            return false
        }
    }
}
