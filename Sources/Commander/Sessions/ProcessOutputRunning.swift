import Foundation

/**
 solid-name: ProcessOutputRunning
 solid-category: abstraction
 solid-description: Contract for running an executable and returning its standard output.
 */
protocol ProcessOutputRunning {
    func run(_ path: String, arguments: [String]) -> String?
}

/**
 solid-name: ProcessOutputRunner
 solid-category: service
 solid-description: Runs an executable with Foundation Process and returns its stdout as a string, or nil on failure.
 */
struct ProcessOutputRunner: ProcessOutputRunning {
    func run(_ path: String, arguments: [String]) -> String? {
        let pipe = Pipe()
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = arguments
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        do {
            try process.run()
            // Read pipe BEFORE waitUntilExit to avoid deadlock when output exceeds buffer
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            return String(data: data, encoding: .utf8)
        } catch {
            return nil
        }
    }
}
