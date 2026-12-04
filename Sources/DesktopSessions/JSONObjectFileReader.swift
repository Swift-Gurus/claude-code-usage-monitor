import Foundation

/**
 solid-name: JSONObjectFileReader
 solid-category: service
 solid-description: Reads a file from disk and deserializes it with JSONSerialization into a dictionary.
 */
struct JSONObjectFileReader: JSONObjectFileReading {
    func readObject(at url: URL) -> JSONObject? {
        // 5. reading data from destinaion, if we read it from SQL database - it changes
        guard let data = try? Data(contentsOf: url) else {
            return nil
        }
        // 6 serializing, if we have xml, bytes, encrypted data this changes
        return (try? JSONSerialization.jsonObject(with: data) as? [String: Any]).map(JSONObject.init)
    }
}
