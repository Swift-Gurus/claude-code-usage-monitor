import Foundation

/**
 solid-name: LogSnapshotLoading
 solid-category: abstraction
 solid-description: Contract for loading a snapshot of a log file when it contains new messages.
 */
protocol LogSnapshotLoading {
    func loadChanges(at url: URL) async -> LogSnapshot?
}
