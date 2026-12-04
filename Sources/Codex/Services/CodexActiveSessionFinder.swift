import Foundation

/**
 solid-name: CodexActiveSessionFinder
 solid-category: service
 solid-description: Lists recently active top level Codex sessions from recent threads and recent rollouts, newest first.
 */
struct CodexActiveSessionFinder {
    private let threadStore: CodexThreadReading
    private let rolloutStore: CodexRolloutReading
    private let sessionMerger: CodexSessionMerging
    private let recentThreshold: TimeInterval

    init(
        threadStore: CodexThreadReading,
        rolloutStore: CodexRolloutReading,
        sessionMerger: CodexSessionMerging,
        recentThreshold: TimeInterval
    ) {
        self.threadStore = threadStore
        self.rolloutStore = rolloutStore
        self.sessionMerger = sessionMerger
        self.recentThreshold = recentThreshold
    }

    func findActiveSessions(now: Date) -> [CodexSession] {
        let childThreadIDs = threadStore.allChildThreadIDs()
        let recentThreads = threadStore.recentThreads(updatedSince: now.addingTimeInterval(-recentThreshold))
        let rolloutByThreadID = rolloutStore.recentParsedRollouts(
            now: now,
            threshold: recentThreshold,
            titlesByID: rolloutStore.indexedSessionTitles()
        )

        var sessions: [CodexSession] = recentThreads.compactMap { thread -> CodexSession? in
            guard !childThreadIDs.contains(thread.id) else {
                return nil
            }
            return sessionMerger.merge(thread: thread, rollout: rolloutByThreadID[thread.id])
        }

        for (threadID, rollout) in rolloutByThreadID where !sessions.contains(where: { $0.threadID == threadID }) {
            guard !childThreadIDs.contains(threadID), now.timeIntervalSince(rollout.updatedAt) <= recentThreshold else { continue }
            sessions.append(CodexSession(rollout: rollout))
        }

        return sessions.sorted { $0.updatedAt > $1.updatedAt }
    }
}
