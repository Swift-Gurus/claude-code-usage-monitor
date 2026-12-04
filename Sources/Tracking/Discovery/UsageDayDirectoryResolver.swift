import Foundation

/**
 solid-name: UsageDayDirectoryResolver
 solid-category: service
 solid-description: Resolves the day folder under an account usage directory. CLI and desktop agents use usage/day, Commander agents use
   usage/commander/day and Codex agents have none.
 */
struct UsageDayDirectoryResolver: AgentDayDirectoryResolving {
    func dayDirectory(claudeDir: String, source: AgentSource, day: String) -> URL? {
        // 40. constructing url
        let usage = URL(fileURLWithPath: claudeDir).appendingPathComponent("usage")
        // 41. deciding how to construct
        switch source {
        case .cli, .desktop:
            return usage.appendingPathComponent(day)

        case .commander:
            return usage.appendingPathComponent("commander").appendingPathComponent(day)

        case .codex:
            return nil
        }
    }
}
