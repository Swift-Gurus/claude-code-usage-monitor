import Foundation

/**
 solid-name: CodexToolResultFormatter
 solid-category: service
 solid-description: Formats Codex tool output and metadata as display text.
 */
struct CodexToolResultFormatter: CodexToolResultFormatting {
    private let textNormalizer: OptionalTextNormalizing
    private let metadataRenderer: MetadataTextRendering

    init(
        textNormalizer: OptionalTextNormalizing,
        metadataRenderer: MetadataTextRendering
    ) {
        self.textNormalizer = textNormalizer
        self.metadataRenderer = metadataRenderer
    }

    func format(rawValue: String?, decodedObject: JSONObject?) -> String? {
        guard let normalizedRawValue = textNormalizer.normalize(rawValue) else {
            return nil
        }
        guard let decodedObject else {
            return normalizedRawValue
        }

        if let output = textNormalizer.normalize(decodedObject.fields["output"] as? String) {
            return output
        }
        guard let metadata = metadataRenderer.render(decodedObject.object(forKey: "metadata")) else {
            return normalizedRawValue
        }
        if let output = decodedObject.fields["output"] as? String, !output.isEmpty {
            return output + "\n\n" + metadata
        }
        return metadata
    }
}
