import SwiftUI

/// Label text and color for an agent's source (CLI/Commander/Desktop/Codex), rendered
/// via the shared HookStatusBadge component.
struct PopoverSourceLabel: Equatable {
    let source: AgentSource

    var text: String {
        switch source {
        case .cli:
            "CLI"

        case .commander:
            "Commander"

        case .desktop:
            "Desktop"

        case .codex:
            "Codex"
        }
    }

    var color: Color {
        switch source {
        case .cli:
            .blue

        case .commander:
            .secondary

        case .desktop:
            .purple

        case .codex:
            .teal
        }
    }
}
