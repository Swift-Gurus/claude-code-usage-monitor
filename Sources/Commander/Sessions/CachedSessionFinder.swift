import Foundation

/**
 solid-name: CachedSessionFinder
 solid-category: decorator
 solid-description: Decorates a SessionFinding with a short lived cache so multiple callers in the same reload cycle share one process
   scan and avoid redundant ps and lsof calls.
 */
final class CachedSessionFinder: SessionFinding {
    private let finder: SessionFinding
    private let lifetime: TimeInterval
    private var cachedSessions: [ActiveSession] = []
    private var cacheTime: Date = .distantPast

    init(finder: SessionFinding, lifetime: TimeInterval) {
        self.finder = finder
        self.lifetime = lifetime
    }

    func findActiveSessions(projectsDir: URL?) -> [ActiveSession] {
        let now = Date()
        if now.timeIntervalSince(cacheTime) < lifetime {
            return cachedSessions
        }
        let sessions = finder.findActiveSessions(projectsDir: projectsDir)
        cachedSessions = sessions
        cacheTime = now
        return sessions
    }
}
