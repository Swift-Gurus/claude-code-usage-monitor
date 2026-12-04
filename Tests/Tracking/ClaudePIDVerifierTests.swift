@testable import ClaudeUsageBarLib
import Testing

@Suite("Claude PID verification")
struct ClaudePIDVerifierTests {
    private func makeSUT(runner: ProcessOutputRunnerStub) -> PSClaudePIDVerifier {
        PSClaudePIDVerifier(runner: runner, parser: PSOutputParser(), matcher: ClaudeCommandMatcher())
    }

    @Test("Keeps only the pids whose command is claude")
    func keepsClaudeProcesses() {
        let runner = ProcessOutputRunnerStub(output: "  101 /usr/local/bin/claude\n  102 /bin/zsh\n")

        let verified = makeSUT(runner: runner).verifiedPIDs(among: [101, 102])

        #expect(verified == [101])
    }

    @Test("Asks ps for all pids in one call")
    func singlePSCall() {
        let runner = ProcessOutputRunnerStub(output: "")

        _ = makeSUT(runner: runner).verifiedPIDs(among: [101, 102, 103])

        #expect(runner.runCount == 1)
        #expect(runner.lastArguments == ["-p", "101,102,103", "-o", "pid=,comm="])
    }

    @Test("Trusts every pid when ps cannot run")
    func failsOpen() {
        let verified = makeSUT(runner: ProcessOutputRunnerStub(output: nil)).verifiedPIDs(among: [101, 102])

        #expect(verified == [101, 102])
    }

    @Test("Skips ps when there is nothing to verify")
    func noPIDs() {
        let runner = ProcessOutputRunnerStub(output: "")

        let verified = makeSUT(runner: runner).verifiedPIDs(among: [])

        #expect(verified.isEmpty)
        #expect(runner.runCount == 0)
    }
}
