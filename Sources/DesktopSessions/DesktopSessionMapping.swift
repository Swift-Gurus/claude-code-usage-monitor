import Foundation

/**
 solid-name: DesktopSessionMapping
 solid-category: abstraction
 solid-description: Contract for turning the fields of a desktop session file into a session, or nothing when the session must be ignored.
 */
protocol DesktopSessionMapping {
    func makeSession(from json: [String: Any]) -> DesktopSession?
}
