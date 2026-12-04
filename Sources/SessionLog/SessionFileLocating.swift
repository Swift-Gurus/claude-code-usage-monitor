import Foundation

/**
 solid-name: SessionFileLocating
 solid-category: abstraction
 solid-description: Contract for turning a user-picked URL (a session file or a folder) into the session JSONL file to open.
 */
protocol SessionFileLocating {
    func locateSessionFile(at url: URL) -> URL?
}
