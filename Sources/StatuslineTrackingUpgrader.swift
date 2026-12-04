import Foundation

/**
 solid-name: StatuslineTrackingUpgrader
 solid-category: utility
 solid-description: Replaces an outdated tracking block in a statusline script with the current snippet.
 */
struct StatuslineTrackingUpgrader: StatuslineScriptPatching {
    private let markers: StatuslineMarkers
    private let snippet: StatuslineTrackingSnippet
    private let placer: StatuslineSnippetPlacing

    init(markers: StatuslineMarkers, snippet: StatuslineTrackingSnippet, placer: StatuslineSnippetPlacing) {
        self.markers = markers
        self.snippet = snippet
        self.placer = placer
    }

    /// Replace old tracking block with current version.
    func patch(scriptAt path: String, usageDir: String) -> Bool {
        do {
            var content = try String(contentsOfFile: path, encoding: .utf8)
            removeOldBlock(from: &content)

            // Inject current version
            let customSnippet = snippet.text(usageDir: usageDir)

            if let placed = placer.place(customSnippet, in: content) {
                content = placed
            } else {
                content += "\n" + customSnippet + "\n"
            }

            try content.write(toFile: path, atomically: true, encoding: .utf8)
            return true
        } catch {
            print("Failed to upgrade tracking in \(path): \(error)")
            return false
        }
    }

    /// Remove old tracking block (between legacy/current marker and end marker).
    private func removeOldBlock(from content: inout String) {
        for marker in [markers.legacy, markers.tracking] {
            if let startRange = content.range(of: marker),
               let endRange = content.range(of: markers.trackingEnd) {
                var endIdx = endRange.upperBound
                if endIdx < content.endIndex, content[endIdx] == "\n" {
                    endIdx = content.index(after: endIdx)
                }
                content.removeSubrange(startRange.lowerBound ..< endIdx)
                break
            }
        }
    }
}
