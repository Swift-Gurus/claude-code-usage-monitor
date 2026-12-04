import Foundation

/**
 solid-name: JSONObjectFileReading
 solid-category: abstraction
 solid-description: Contract for reading a file holding one JSON object into a dictionary, or nothing when it cannot be read.
 */
protocol JSONObjectFileReading {
    func readObject(at url: URL) -> JSONObject?
}
