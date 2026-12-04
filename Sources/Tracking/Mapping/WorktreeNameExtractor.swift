import Foundation

/**
 solid-name: WorktreeNameExtractor
 solid-category: service
 solid-description: Finds the worktree name after the first matching worktree marker in a path. The markers cover the CLI and desktop layouts.
 */
struct WorktreeNameExtractor: WorktreeNameExtracting {
    private let markers: [String]

    init(markers: [String]) {
        self.markers = markers
    }

    /// Extract worktree name from a path. Checks both CLI and desktop patterns.
    func worktreeName(from path: String) -> String {
        // 14. estracging paths for the worktrees, if the layout changes or new path need to be considered
        // the class changes
        for marker in markers {
            guard let range = path.range(of: marker) else {
                continue
            }
            let name = path[range.upperBound...].prefix { $0 != "/" }
            if !name.isEmpty {
                return String(name)
            }
        }
        return ""
    }
}
