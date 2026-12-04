@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: JSONObjectSUT
 solid-category: test-fixture
 solid-description: Builds the JSON object decoder, metadata renderer, tool result formatter and file reader and exposes their results as
   JSON objects and text.
 */
struct JSONObjectSUT {
    private let decoder = JSONDictionaryDecoder(dataDecoder: JSONDecoder(), valueConverter: JSONValueDictionaryConverter())
    private let renderer = MetadataTextRenderer()
    private let formatter = CodexToolResultFormatter(textNormalizer: WhitespaceTextNormalizer(), metadataRenderer: MetadataTextRenderer())
    private let reader = JSONObjectFileReader()
    private let directory = FileManager.default.temporaryDirectory.appendingPathComponent("JSONObject-\(UUID().uuidString)")

    func decoded(_ raw: String?) -> JSONObject? {
        decoder.decode(raw)
    }

    func rendered(_ metadata: [String: Any]) -> String? {
        renderer.render(JSONObject(fields: metadata))
    }

    func renderedWithoutMetadata() -> String? {
        renderer.render(nil)
    }

    func formatted(raw: String?, object: [String: Any]) -> String? {
        formatter.format(rawValue: raw, decodedObject: JSONObject(fields: object))
    }

    func formattedWithoutObject(raw: String?) -> String? {
        formatter.format(rawValue: raw, decodedObject: nil)
    }

    func read(fileContaining content: String?) throws -> JSONObject? {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("file.json")
        if let content {
            try Data(content.utf8).write(to: url)
        }
        return reader.readObject(at: url)
    }

    func remove() {
        try? FileManager.default.removeItem(at: directory)
    }
}
