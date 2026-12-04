import Foundation

/**
 solid-name: FileModificationDateReading
 solid-category: abstraction
 solid-description: Contract for reading when a file was last modified.
 */
protocol FileModificationDateReading {
    func modificationDate(of url: URL) -> Date?
}
