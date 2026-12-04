import Foundation

/**
 solid-name: DesktopSessionScanning
 solid-category: abstraction
 solid-description: Contract for discovering the active Claude desktop app sessions. Implementations may need to run on the main thread.
 */
protocol DesktopSessionScanning {
    func findActiveSessions() -> [DesktopSession]
}
