import Foundation

/**
 solid-name: AITitleReporting
 solid-category: abstraction
 solid-description: Contract for reading the last AI generated title of a transcript.
 */
protocol AITitleReporting {
    var aiTitle: String { get }
}

/**
 solid-name: AITitleTracker
 solid-category: service
 solid-description: Remembers the last non empty ai-title entry of a transcript.
 */
final class AITitleTracker: JSONLEntryObserving, AITitleReporting {
    private(set) var aiTitle = ""

    func observe(_ entry: JSONLEntry) {
        if entry.type == "ai-title", let title = entry.aiTitle, !title.isEmpty {
            aiTitle = title
        }
    }
}
