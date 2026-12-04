import Foundation

/**
 solid-name: DesktopSessionTranscriptChecking
 solid-category: abstraction
 solid-description: Contract for checking whether a desktop session has a Claude project transcript.
 */
protocol DesktopSessionTranscriptChecking {
    func hasTranscript(for session: DesktopSession) -> Bool
}
