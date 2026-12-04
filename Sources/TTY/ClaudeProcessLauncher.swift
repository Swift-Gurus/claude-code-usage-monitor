import Darwin
import Foundation

/**
 solid-name: ClaudeProcessLauncher
 solid-category: service
 solid-description: Starts the claude executable in a working directory with its standard streams on the child side of a pseudo terminal.
   The nesting detection variables are removed from the environment so the child starts. The child side is closed after the start, and both
   sides are closed when the start fails.
 */
struct ClaudeProcessLauncher: ClaudeProcessLaunching {
    private let executablePath: String
    private let removedEnvironmentKeys: [String]

    init(executablePath: String, removedEnvironmentKeys: [String]) {
        self.executablePath = executablePath
        self.removedEnvironmentKeys = removedEnvironmentKeys
    }

    func launch(arguments: [String], workingDir: String, channel: PTYChannel) -> Process? {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executablePath)
        process.arguments = arguments
        process.currentDirectoryURL = URL(fileURLWithPath: workingDir)
        process.environment = removedEnvironmentKeys.reduce(into: ProcessInfo.processInfo.environment) { $0.removeValue(forKey: $1) }

        let childHandle = FileHandle(fileDescriptor: channel.childFD, closeOnDealloc: false)
        process.standardInput = childHandle
        process.standardOutput = childHandle
        process.standardError = childHandle

        do {
            try process.run()
        } catch {
            close(channel.parentFD)
            close(channel.childFD)
            return nil
        }
        close(channel.childFD)
        return process
    }
}
