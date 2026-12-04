@testable import ClaudeUsageBarLib

/**
 solid-name: ProcessOutputRunnerStub
 solid-category: test-double
 solid-description: Returns fixed process output and records the arguments of the last run.
 */
final class ProcessOutputRunnerStub: ProcessOutputRunning {
    private let output: String?
    private(set) var lastArguments: [String] = []
    private(set) var runCount = 0

    init(output: String?) {
        self.output = output
    }

    func run(_: String, arguments: [String]) -> String? {
        runCount += 1
        lastArguments = arguments
        return output
    }
}
