import Foundation

/**
 solid-name: PSClaudePIDVerifier
 solid-category: service
 solid-description: Verifies Claude processes with a single ps call, which handles process id reuse. When ps cannot run every pid is trusted.
 */
struct PSClaudePIDVerifier: ClaudePIDVerifying {
    private let runner: ProcessOutputRunning
    private let parser: ProcessListParsing
    private let matcher: ClaudeCommandMatching
    private let executablePath = "/bin/ps"

    init(runner: ProcessOutputRunning, parser: ProcessListParsing, matcher: ClaudeCommandMatching) {
        self.runner = runner
        self.parser = parser
        self.matcher = matcher
    }

    func verifiedPIDs(among pids: [Int]) -> Set<Int> {
        guard !pids.isEmpty else {
            return []
        }
        // 10. preparing arguments for the proccess
        let pidArgument = pids.map(String.init).joined(separator: ",")
        // 11. managing the Proccess
        guard let output = runner.run(executablePath, arguments: ["-p", pidArgument, "-o", "pid=,comm="]) else {
            // If ps fails, assume all PIDs are valid (fail open)
            return Set(pids)
        }
        return Set(parser.parse(output).filter { matcher.isClaude(command: $0.command) }.map(\.pid))
    }
}
