import Foundation

/**
 solid-name: TranscriptScanning
 solid-category: abstraction
 solid-description: Contract for streaming the decoded entries of a transcript file to a set of observers.
 */
protocol TranscriptScanning {
    func scan(at url: URL, observers: [JSONLEntryObserving])
}
