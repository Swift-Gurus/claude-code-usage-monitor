import Foundation

/**
 solid-name: FakeProcess
 solid-category: test-fixture
 solid-description: Runs a real sleeping child process under a chosen executable name so process liveness and ps name checks see a genuine PID.
 */
final class FakeProcess {
    let pid: Int
    private let process = Process()

    init(named name: String, in directory: URL) throws {
        let linkDirectory = directory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: linkDirectory, withIntermediateDirectories: true)
        let link = linkDirectory.appendingPathComponent(name)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: URL(fileURLWithPath: "/bin/sleep"))
        process.executableURL = link
        process.arguments = ["600"]
        try process.run()
        pid = Int(process.processIdentifier)
    }

    func terminate() {
        guard process.isRunning else {
            return
        }
        process.terminate()
        process.waitUntilExit()
    }
}
