import Foundation

/**
 solid-name: SpawnedByParentIDReading
 solid-category: abstraction
 solid-description: Contract for reading the parent session id that a bare child transcript names in its spawned-by marker.
 */
protocol SpawnedByParentIDReading {
    func parentSessionID(of file: URL) -> String?
}
