/**
 solid-name: CodexSessionInspectorMaking
 solid-category: abstraction
 solid-description: Contract for creating a Codex session inspector rooted at a given Codex home.
 */
protocol CodexSessionInspectorMaking {
    func makeInspector(paths: CodexPaths) -> CodexSessionInspecting
}
