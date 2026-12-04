@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: HookLineParsingTests
 solid-category: unit-test
 solid-description: Verifies how hook progress, attachment and stop summary transcript lines become hook chips.
 */
@Suite("Hook Line Parsing")
struct HookLineParsingTests {
    private let sut = ClaudeLogParsingSUT()
    private let bashTool = #"{"command":"ls"}"#

    @Test("Progress line attaches a started chip to the assistant tool message")
    func progressAttachesStartedChip() throws {
        let tool = sut.lines.assistantToolUse(messageID: "m1", toolID: "t1", name: "Bash", input: bashTool)

        let messages = try sut.parse([tool, sut.lines.hookProgress(toolUseID: "t1", uuid: "u1")])

        #expect(messages.count == 1)
        let call = try #require(messages.first?.toolCalls.last)
        #expect(call.id == "hook-u1")
        #expect(call.name == "Hook")
        let chip = try #require(call.data.hookData)
        #expect(chip.status == .progress)
        #expect(chip.hookEvent == "PreToolUse")
        #expect(chip.hookName == "PreToolUse:Bash")
        #expect(chip.command == "check.sh")
        #expect(chip.toolUseID == "t1")
    }

    @Test("Progress line without a tool message becomes a system message")
    func progressWithoutToolBecomesSystemMessage() throws {
        let messages = try sut.parse([sut.lines.hookProgress(toolUseID: "t9", uuid: "u1")])

        #expect(messages.count == 1)
        #expect(messages.first?.id == "system-0")
        #expect(messages.first?.role == .system)
        #expect(messages.first.map(sut.hooks)?.first?.status == .progress)
    }

    @Test("Success attachment keeps output, duration and exit code")
    func successAttachmentKeepsOutput() throws {
        let body = #""type":"hook_success","hookEvent":"PostToolUse","hookName":"PostToolUse:Bash","toolUseID":"t1","#
            + #""command":"run.sh","stdout":"out","stderr":"","exitCode":0,"durationMs":42,"content":"ctx""#

        let chip = try parseSingleChip(body)

        #expect(chip.status == .success)
        #expect(chip.command == "run.sh")
        #expect(chip.stdout == "out")
        #expect(chip.stderr == nil)
        #expect(chip.exitCode == 0)
        #expect(chip.durationMs == 42)
        #expect(chip.context == "ctx")
        #expect(chip.errorMessage == nil)
    }

    @Test("Blocking error attachment reads the nested error")
    func blockingErrorAttachmentReadsNestedError() throws {
        let body = #""type":"hook_blocking_error","hookEvent":"PreToolUse","toolUseID":"t1","durationMs":7,"#
            + #""blockingError":{"command":"gate.sh","blockingError":"denied","exitCode":2}"#

        let chip = try parseSingleChip(body)

        #expect(chip.status == .blockingError)
        #expect(chip.hookName == "PreToolUse")
        #expect(chip.command == "gate.sh")
        #expect(chip.errorMessage == "denied")
        #expect(chip.exitCode == 2)
        #expect(chip.durationMs == 7)
        #expect(chip.stdout == nil)
    }

    @Test("Blocking error attachment falls back to the attachment command")
    func blockingErrorFallsBackToAttachmentCommand() throws {
        let body = #""type":"hook_blocking_error","toolUseID":"t1","command":"outer.sh","blockingError":{}"#

        let chip = try parseSingleChip(body)

        #expect(chip.command == "outer.sh")
        #expect(chip.errorMessage == nil)
    }

    @Test("System message attachment keeps its content as context")
    func systemMessageAttachmentKeepsContext() throws {
        let body = #""type":"hook_system_message","hookEvent":"Stop","toolUseID":"t1","command":"say.sh","content":"hello""#

        let chip = try parseSingleChip(body)

        #expect(chip.status == .systemMessage)
        #expect(chip.context == "hello")
        #expect(chip.durationMs == nil)
    }

    @Test("Cancelled attachment reports the cancellation")
    func cancelledAttachmentReportsCancellation() throws {
        let body = #""type":"hook_cancelled","hookEvent":"Stop","toolUseID":"t1","command":"slow.sh","durationMs":9"#

        let chip = try parseSingleChip(body)

        #expect(chip.status == .cancelled)
        #expect(chip.errorMessage == "Cancelled")
        #expect(chip.durationMs == 9)
    }

    @Test("Unknown attachment types produce no chip")
    func unknownAttachmentTypesProduceNoChip() throws {
        let messages = try sut.parse([sut.lines.attachment(#""type":"something_else","toolUseID":"t1""#, uuid: "u1")])

        #expect(messages.isEmpty)
    }

    @Test("Additional context joins content lines")
    func additionalContextJoinsContentLines() throws {
        let body = #""type":"hook_additional_context","hookEvent":"SessionStart","toolUseID":"t1","content":["a","b"]"#

        let chip = try parseSingleChip(body)

        #expect(chip.status == .systemMessage)
        #expect(chip.hookName == "SessionStart")
        #expect(chip.context == "a\nb")
        #expect(chip.command.isEmpty)
    }

    @Test("Additional context accepts a plain string and drops an empty one")
    func additionalContextAcceptsStringContent() throws {
        let stringBody = #""type":"hook_additional_context","hookEvent":"S","toolUseID":"t1","content":"text""#
        let emptyBody = #""type":"hook_additional_context","hookEvent":"S","toolUseID":"t1","content":"""#

        #expect(try parseSingleChip(stringBody).context == "text")
        #expect(try parseSingleChip(emptyBody).context == nil)
    }

    @Test("Stop summary completes an existing chip")
    func stopSummaryCompletesExistingChip() throws {
        let tool = sut.lines.assistantToolUse(messageID: "m1", toolID: "t1", name: "Bash", input: bashTool)
        let summary = sut.lines.stopHookSummary(toolUseID: "t1", uuid: "u2", infos: #"[{"command":"x","durationMs":5}]"#, errors: "[]")

        let messages = try sut.parse([tool, sut.lines.hookProgress(toolUseID: "t1", uuid: "u1"), summary])

        #expect(messages.count == 1)
        let call = try #require(messages.first?.toolCalls.last)
        #expect(call.id == "hook-u2-complete")
        let chip = try #require(call.data.hookData)
        #expect(chip.status == .success)
        #expect(chip.durationMs == 5)
        #expect(chip.command == "check.sh")
        #expect(chip.errorMessage == nil)
    }

    @Test("Stop summary with errors completes the chip as blocked")
    func stopSummaryWithErrorsBlocksChip() throws {
        let tool = sut.lines.assistantToolUse(messageID: "m1", toolID: "t1", name: "Bash", input: bashTool)
        let summary = sut.lines.stopHookSummary(toolUseID: "t1", uuid: "u2", infos: #"[{"durationMs":5}]"#, errors: #"["bad"]"#)

        let messages = try sut.parse([tool, sut.lines.hookProgress(toolUseID: "t1", uuid: "u1"), summary])

        let chip = try #require(messages.first?.toolCalls.last?.data.hookData)
        #expect(chip.status == .blockingError)
        #expect(chip.errorMessage == "bad")
    }

    @Test("Stop summary without a chip becomes a system message with one chip per hook")
    func stopSummaryWithoutChipBecomesSystemMessage() throws {
        let infos = #"[{"command":"a.sh","durationMs":1},{"command":"b.sh","durationMs":2}]"#
        let summary = sut.lines.stopHookSummary(toolUseID: "t1", uuid: "u2", infos: infos, errors: #"["boom"]"#)

        let messages = try sut.parse([summary])

        let message = try #require(messages.first)
        #expect(message.id == "system-0")
        #expect(message.role == .system)
        #expect(message.toolCalls.map(\.id) == ["hook-u2-0", "hook-u2-1"])
        let chips = sut.hooks(in: message)
        #expect(chips.map(\.command) == ["a.sh", "b.sh"])
        #expect(chips.map(\.status) == [.blockingError, .success])
        #expect(chips.map(\.errorMessage) == ["boom", nil])
        #expect(chips.map(\.hookName) == ["Stop", "Stop"])
    }

    @Test("Stop summary without hooks produces no message")
    func stopSummaryWithoutHooksProducesNoMessage() throws {
        let summary = sut.lines.stopHookSummary(toolUseID: "t1", uuid: "u2", infos: "[]", errors: "[]")

        #expect(try sut.parse([summary]).isEmpty)
    }

    private func parseSingleChip(_ attachmentBody: String) throws -> HookToolData {
        let messages = try sut.parse([sut.lines.attachment(attachmentBody, uuid: "u1")])
        let message = try #require(messages.first)
        return try #require(sut.hooks(in: message).first)
    }
}
