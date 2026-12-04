/**
 solid-name: SessionPathEncoderAdapter
 solid-category: utility
 solid-description: Encodes a filesystem path into the project directory name format Claude Code uses by replacing slashes, dots and
   underscores with dashes.
 */
struct SessionPathEncoderAdapter: SessionPathEncoding {
    /// Claude Code replaces `/`, `.`, and `_` with `-`.
    /// e.g. "/Users/foo/.ai_rules" → "-Users-foo--ai-rules"
    func encodeProjectPath(_ path: String) -> String {
        path.replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ".", with: "-")
            .replacingOccurrences(of: "_", with: "-")
    }
}
