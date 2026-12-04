import Foundation

protocol CodexSessionListing {
    var homePath: String { get }

    func findActiveSessions(now: Date) -> [CodexSession]
}

protocol CodexSessionInspecting: CodexSessionListing {
    func session(threadID: String, now: Date) -> CodexSession?
    func childSessions(parentThreadID: String, now: Date) -> [CodexSession]
    func rolloutEvents(threadID: String, limit: Int) -> [CodexRolloutEvent]
    func rolloutURL(threadID: String) -> URL?
}

struct CodexSessionRepository: CodexSessionInspecting {
    private let paths: CodexPaths
    private let threadStore: CodexThreadReading
    private let rolloutStore: CodexRolloutReading
    private let sessionMerger: CodexSessionMerging
    private let activeSessionFinder: CodexActiveSessionFinder

    var homePath: String {
        paths.homePath
    }

    init(
        paths: CodexPaths,
        threadStore: CodexThreadReading,
        rolloutStore: CodexRolloutReading,
        sessionMerger: CodexSessionMerging,
        activeSessionFinder: CodexActiveSessionFinder
    ) {
        self.paths = paths
        self.threadStore = threadStore
        self.rolloutStore = rolloutStore
        self.sessionMerger = sessionMerger
        self.activeSessionFinder = activeSessionFinder
    }

    func session(threadID: String, now _: Date) -> CodexSession? {
        let title = rolloutStore.indexedSessionTitles()[threadID] ?? ""
        let thread = threadStore.thread(id: threadID)
        let rollout = rolloutStore.parsedRollout(threadID: threadID, fallbackTitle: title)
        return sessionMerger.merge(thread: thread, rollout: rollout)
    }

    func childSessions(parentThreadID: String, now: Date) -> [CodexSession] {
        threadStore
            .childThreadIDs(parentThreadID: parentThreadID)
            .compactMap { session(threadID: $0, now: now) }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    func rolloutEvents(threadID: String, limit: Int) -> [CodexRolloutEvent] {
        rolloutStore.rolloutEvents(threadID: threadID, limit: limit)
    }

    func rolloutURL(threadID: String) -> URL? {
        rolloutStore.rolloutURL(threadID: threadID)
    }

    func findActiveSessions(now: Date) -> [CodexSession] {
        activeSessionFinder.findActiveSessions(now: now)
    }
}
