@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: AgentTrackerSUT
 solid-category: test-fixture
 solid-description: Single entry point that agent tracking tests use to start fake processes, reload the tracker and wait for its output files,
   hiding how the tracker graph is built.
 */
@MainActor
final class AgentTrackerSUT {
    let fixture: AgentTrackerFixture
    private let tracker: AgentTracker
    private var processes: [FakeProcess] = []

    var subagentDetails: [Int: [SubagentInfo]] {
        tracker.subagentDetails
    }

    var parentToolCounts: [Int: [String: Int]] {
        tracker.parentToolCounts
    }

    init() throws {
        fixture = try AgentTrackerFixture()
        tracker = AgentTrackerFactory().makeTracker(
            accounts: [fixture.account],
            codexSessions: CodexSessionInspectorStub(homePath: fixture.root.path, storedSession: nil, acceptedNow: .distantPast),
            desktopSessions: DesktopSessionScannerStub(sessions: [])
        )
    }

    func startProcess(named name: String) throws -> FakeProcess {
        let process = try FakeProcess(named: name, in: fixture.root)
        processes.append(process)
        return process
    }

    func reload() async -> [AgentInfo] {
        await withCheckedContinuation { continuation in
            tracker.reload { continuation.resume() }
        }
        return tracker.activeAgents
    }

    func waitForFile(at url: URL) async -> Data? {
        await eventually { try? Data(contentsOf: url) }
    }

    /// The details published for the agent, or none when nothing is published in time.
    func waitForSubagentDetails(pid: Int) async -> [SubagentInfo] {
        await eventually { tracker.subagentDetails[pid] } ?? []
    }

    /// The parent tool counts published for the agent, or none when nothing is published in time.
    func waitForParentToolCounts(pid: Int) async -> [String: Int] {
        await eventually { tracker.parentToolCounts[pid] } ?? [:]
    }

    func tearDown() {
        processes.forEach { $0.terminate() }
        fixture.remove()
    }

    private func eventually<Value>(_ read: () -> Value?) async -> Value? {
        for _ in 0 ..< 100 {
            if let value = read() {
                return value
            }
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
        return nil
    }
}
