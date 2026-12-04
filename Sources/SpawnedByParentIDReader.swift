import Foundation

/**
 solid-name: SpawnedByParentIDReader
 solid-category: service
 solid-description: Reads the parent session id from the spawned-by marker in the first user message of an sdk-cli transcript.
 */
struct SpawnedByParentIDReader: SpawnedByParentIDReading {
    private let firstUserRecords: FirstUserRecordReading
    private let marker = "# spawned-by: "

    init(firstUserRecords: FirstUserRecordReading) {
        self.firstUserRecords = firstUserRecords
    }

    func parentSessionID(of file: URL) -> String? {
        // processing string the split changes the class changes as well
        // json parsing if the format changes the class changes as well
        let record = firstUserRecords.firstUserRecord(in: file)
        guard record["entrypoint"] as? String == "sdk-cli",
              let message = record["message"] as? [String: Any],
              let content = message["content"] as? String
        else {
            return nil
        }

        // sanitizing string -> if the format changes the class changes as well
        guard content.hasPrefix(marker) else {
            return nil
        }
        let firstLine = content.dropFirst(marker.count).prefix { !$0.isNewline }
        let parentID = firstLine.trimmingCharacters(in: .whitespacesAndNewlines)
        return parentID.isEmpty ? nil : parentID
    }
}
