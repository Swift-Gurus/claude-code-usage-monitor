@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("LogViewerViewModel")
struct LogViewerViewModelTests {
    private let directories = IsolatedTemporaryDirectoryProvider()
    private let fixtures = LogMessageFixtures()

    private var scenarioMessages: [LogMessage] {
        [
            fixtures.makeMessage(LogMessageSpec(id: "u1", role: .user, text: ["hello"])),
            fixtures.makeMessage(LogMessageSpec(
                id: "a1",
                role: .assistant,
                model: "claude-sonnet-4-5",
                toolCalls: [fixtures.makeTodoWrite(id: "t1", statuses: ["completed", "pending", "completed"])]
            )),
            fixtures.makeMessage(LogMessageSpec(id: "empty", role: .assistant)),
            fixtures.makeMessage(LogMessageSpec(id: "think", role: .assistant, thinking: "hmm")),
            fixtures.makeMessage(LogMessageSpec(id: "u2", role: .user, toolResults: ["t1": "ok"])),
            fixtures.makeMessage(LogMessageSpec(id: "a2", role: .assistant, toolCalls: [fixtures.makePlanPrompt(id: "plan1")]))
        ]
    }

    @Test("Starts loading with no derived state")
    func initialState() throws {
        try directories.withDirectory { directory in
            let sut = try LogViewerViewModelSUT(directory: directory, messages: scenarioMessages)

            #expect(sut.viewModel.isLoading)
            #expect(sut.viewModel.messages.isEmpty)
            #expect(sut.viewModel.displayedMessages.isEmpty)
            #expect(sut.viewModel.pendingPrompt == nil)
        }
    }

    @Test("Loading derives displayed messages, tasks, tool results and the pending prompt")
    func derivesState() async throws {
        try await directories.withDirectory { directory in
            let sut = try LogViewerViewModelSUT(directory: directory, messages: scenarioMessages)

            await sut.viewModel.loadMessages()

            #expect(!sut.viewModel.isLoading)
            #expect(sut.viewModel.messages.map(\.id) == ["u1", "a1", "empty", "think", "u2", "a2"])
            #expect(sut.viewModel.displayedMessages.map(\.id) == ["u1", "a1", "think", "a2"])
            #expect(sut.viewModel.taskList.map(\.status) == ["completed", "pending", "completed"])
            #expect(sut.viewModel.completedTaskCount == 2)
            #expect(sut.viewModel.toolResultLookup == ["t1": "ok"])
            #expect(sut.viewModel.pendingPrompt?.id == "plan1")
            #expect(sut.viewModel.sessionStats.tools.total > 0)
            #expect(sut.viewModel.sessionStats == SessionStatsAggregatorFactory().makeAggregator(messages: scenarioMessages).aggregate())
        }
    }

    @Test("Loading an unchanged file does not parse it again")
    func skipsUnchangedFile() async throws {
        try await directories.withDirectory { directory in
            let sut = try LogViewerViewModelSUT(directory: directory, messages: scenarioMessages)

            await sut.viewModel.loadMessages()
            await sut.viewModel.loadMessages()

            #expect(sut.parser.parseCount == 1)
            #expect(sut.viewModel.messages.count == 6)
        }
    }

    @Test("Loading a file without messages keeps the state empty but stops loading")
    func emptyFile() async throws {
        try await directories.withDirectory { directory in
            let sut = try LogViewerViewModelSUT(directory: directory, messages: [])

            await sut.viewModel.loadMessages()

            #expect(!sut.viewModel.isLoading)
            #expect(sut.viewModel.messages.isEmpty)
        }
    }

    @Test("Labels roles by user, hook and resolved model name")
    func roleLabels() throws {
        try directories.withDirectory { directory in
            let sut = try LogViewerViewModelSUT(directory: directory, messages: [])
            let model = "claude-sonnet-4-5"

            #expect(sut.viewModel.roleLabel(fixtures.makeMessage(LogMessageSpec(id: "1", role: .user))) == "User")
            #expect(sut.viewModel.roleLabel(fixtures.makeMessage(LogMessageSpec(id: "2", role: .system))) == "Hook")
            #expect(sut.viewModel.roleLabel(fixtures.makeMessage(LogMessageSpec(id: "3", role: .assistant))) == "Assistant")
            #expect(
                sut.viewModel.roleLabel(fixtures.makeMessage(LogMessageSpec(id: "4", role: .assistant, model: model)))
                    == ClaudeModel.from(modelID: model).displayName
            )
        }
    }
}
