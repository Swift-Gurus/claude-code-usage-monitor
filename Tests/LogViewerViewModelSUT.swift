@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: LogViewerViewModelSUT
 solid-category: test-fixture
 solid-description: Assembles a log viewer view model over a temporary log file, a stub parser and a fixed URL resolver.
 */
struct LogViewerViewModelSUT {
    let parser: LogMessageParserStub
    let viewModel: LogViewerViewModel

    init(directory: URL, messages: [LogMessage]) throws {
        let logURL = directory.appendingPathComponent("session.jsonl")
        try Data("{}".utf8).write(to: logURL)
        parser = LogMessageParserStub(messages: messages)
        viewModel = LogViewerViewModel(
            location: LogFileLocation(
                agent: AgentInfoStub().makeAgent(pid: 1),
                target: .parent,
                urlResolver: LogURLResolverStub(url: logURL)
            ),
            snapshots: CachedLogSnapshotLoader(
                parser: parser,
                fileSystem: FileManager.default,
                stateBuilder: LogDerivedStateBuilder()
            ),
            roleLabeler: LogRoleLabeler(modelResolver: ClaudeModelAdapter()),
            lifecycle: LogViewLifecycle()
        )
    }
}
