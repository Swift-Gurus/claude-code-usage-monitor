import Foundation

/**
 solid-name: TranscriptActivityChecking
 solid-category: abstraction
 solid-description: Contract for deciding whether the transcripts of an agent changed recently.
 */
protocol TranscriptActivityChecking {
    func hasRecentActivity(for agent: AgentInfo, now: Date) -> Bool
}
