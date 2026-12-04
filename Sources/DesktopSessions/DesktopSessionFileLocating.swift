import Foundation

/**
 solid-name: DesktopSessionFileLocating
 solid-category: abstraction
 solid-description: Contract for listing the session files the Claude desktop app has written.
 */
protocol DesktopSessionFileLocating {
    func sessionFiles() -> [URL]
}
