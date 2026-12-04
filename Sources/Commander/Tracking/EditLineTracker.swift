import Foundation

/**
 solid-name: EditLineReporting
 solid-category: abstraction
 solid-description: Contract for reading the line changes resolved from observed edit tool calls.
 */
protocol EditLineReporting {
    var lineTotals: LineChangeTotals { get }
}

/**
 solid-name: EditLineTracker
 solid-category: service
 solid-description: Tracks pending Edit and Write tool calls and resolves their line counts from toolUseResult.structuredPatch (accurate,
   parent session) when available, falling back to input old and new strings otherwise (subagent files don't record structuredPatch).
 */
final class EditLineTracker: JSONLEntryObserving, EditLineReporting {
    private let lineCounter: TextLineCounting
    private var resolved = LineChangeTotals()
    private var pending: [String: JSONLToolCall] = [:]

    /// Apply input-based fallback for any tool calls whose structured
    /// result was never observed (typical for subagent JSONL files).
    var lineTotals: LineChangeTotals {
        var totals = resolved
        for call in pending.values {
            switch call.name {
            case "Edit":
                totals.removed += lineCounter.lineCount(of: call.input.old_string)
                totals.added += lineCounter.lineCount(of: call.input.new_string)

            case "Write":
                totals.added += lineCounter.lineCount(of: call.input.content)

            default:
                break
            }
        }
        return totals
    }

    init(lineCounter: TextLineCounting) {
        self.lineCounter = lineCounter
    }

    func observe(_ entry: JSONLEntry) {
        // Count line changes from Edit/Write tool calls.
        // Parent-session JSONL records `toolUseResult.structuredPatch`
        // for accurate +/- counts; subagent files don't, so we fall
        // back to input old_string/new_string lengths in lineTotals.
        if entry.type == "assistant", let message = entry.message {
            message.toolCalls.forEach(observeToolUse)
        }
        if entry.type == "user" {
            observeToolResult(id: entry.message?.toolResultID, result: entry.toolUseResult)
        }
    }

    private func observeToolUse(_ call: JSONLToolCall) {
        guard let id = call.id, call.editsFiles else {
            return
        }
        pending[id] = call
    }

    private func observeToolResult(id: String?, result: JSONLToolUseResult?) {
        guard let id, let result else {
            return
        }
        // Even if structuredPatch is empty (e.g. no-op edit), an explicit
        // result supersedes the input-based fallback.
        let (added, removed) = result.addedRemoved
        resolved.added += added
        resolved.removed += removed
        pending.removeValue(forKey: id)
    }
}
