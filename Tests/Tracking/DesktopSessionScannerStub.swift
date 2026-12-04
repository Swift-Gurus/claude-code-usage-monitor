@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: DesktopSessionScannerStub
 solid-category: test-double
 solid-description: Supplies a fixed list of desktop sessions instead of scanning the desktop app folders.
 */
struct DesktopSessionScannerStub: DesktopSessionScanning {
    let sessions: [DesktopSession]

    func findActiveSessions() -> [DesktopSession] {
        sessions
    }
}
