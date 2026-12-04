import Foundation

/**
 solid-name: MetadataTextRenderer
 solid-category: utility
 solid-description: Renders metadata dictionary values as sorted display text.
 */
struct MetadataTextRenderer: MetadataTextRendering {
    func render(_ metadata: JSONObject?) -> String? {
        guard let metadata, !metadata.fields.isEmpty else {
            return nil
        }
        return metadata.fields
            .sorted { $0.key < $1.key }
            .map { "\($0.key): \($0.value)" }
            .joined(separator: "\n")
    }
}
