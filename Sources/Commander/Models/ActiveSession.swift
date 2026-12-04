import Foundation

/**
 solid-name: ActiveSession
 solid-category: model
 solid-description: A running Claude process mapped to its working directory and JSONL transcript.
 */
public struct ActiveSession {
    public let pid: Int
    public let workingDir: String
    public let jsonlURL: URL
    public let sessionID: String

    public init(pid: Int, workingDir: String, jsonlURL: URL, sessionID: String) {
        self.pid = pid
        self.workingDir = workingDir
        self.jsonlURL = jsonlURL
        self.sessionID = sessionID
    }
}
