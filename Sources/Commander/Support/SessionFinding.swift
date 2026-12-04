import Foundation

/**
 solid-name: SessionFinding
 solid-category: abstraction
 solid-description: Contract for discovering active Commander-spawned Claude sessions via process scanning.
 */
protocol SessionFinding {
    func findActiveSessions(projectsDir: URL?) -> [ActiveSession]
}
