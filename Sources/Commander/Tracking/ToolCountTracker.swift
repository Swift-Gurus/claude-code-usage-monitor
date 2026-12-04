import Foundation

/**
 solid-name: ToolCountReporting
 solid-category: abstraction
 solid-description: Contract for reading how often each tool was called.
 */
protocol ToolCountReporting {
    var toolCounts: [String: Int] { get }
}

/**
 solid-name: ToolCountTracker
 solid-category: service
 solid-description: Counts tool calls per tool name across assistant transcript entries.
 */
final class ToolCountTracker: JSONLEntryObserving, ToolCountReporting {
    private(set) var toolCounts: [String: Int] = [:]

    func observe(_ entry: JSONLEntry) {
        guard entry.type == "assistant", let message = entry.message else {
            return
        }
        for toolCall in message.toolCalls {
            toolCounts[toolCall.name, default: 0] += 1
        }
    }
}
