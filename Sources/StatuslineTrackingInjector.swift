import Foundation

/**
 solid-name: StatuslineTrackingInjector
 solid-category: utility
 solid-description: Adds the tracking snippet to a custom statusline script that has no tracking block yet.
 */
struct StatuslineTrackingInjector: StatuslineScriptPatching {
    private let markers: StatuslineMarkers
    private let snippet: StatuslineTrackingSnippet
    private let placer: StatuslineSnippetPlacing

    init(markers: StatuslineMarkers, snippet: StatuslineTrackingSnippet, placer: StatuslineSnippetPlacing) {
        self.markers = markers
        self.snippet = snippet
        self.placer = placer
    }

    /// Inject tracking snippet with a custom usage directory path.
    func patch(scriptAt path: String, usageDir: String) -> Bool {
        do {
            var content = try String(contentsOfFile: path, encoding: .utf8)
            guard !content.contains(markers.tracking) else {
                return true
            }

            // Build a customized tracking snippet with the right usage dir
            let customSnippet = snippet.text(usageDir: usageDir)

            if let placed = placer.place(customSnippet, in: content) {
                content = placed
            } else {
                let preamble = """
                input=$(cat)
                \(customSnippet)
                """
                if content.hasPrefix("#!") {
                    if let newline = content.firstIndex(of: "\n") {
                        let next = content.index(after: newline)
                        content.insert(contentsOf: "\n" + preamble + "\n", at: next)
                    }
                } else {
                    content = preamble + "\n" + content
                }
            }

            try content.write(toFile: path, atomically: true, encoding: .utf8)
            return true
        } catch {
            print("Failed to inject tracking into \(path): \(error)")
            return false
        }
    }
}
