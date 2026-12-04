import Foundation

/**
 solid-name: PIDMetadata
 solid-category: model
 solid-description: Per-PID project names and session IDs read from the sidecar files of one day directory.
 */
struct PIDMetadata {
    var projects: [String: String] = [:]
    var sessions: [String: String] = [:]
}
