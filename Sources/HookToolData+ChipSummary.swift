public extension HookToolData {
    /// Short display text for the hook chip: name, state and either the command or the injected context size.
    var chipSummary: String {
        let statusTag = switch status {
        case .progress:
            " · started"

        case .success:
            " · done"

        case .blockingError:
            " · blocked"

        case .cancelled:
            " · cancelled"

        case .systemMessage, .none:
            ""
        }
        let cmd = command.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cmd.isEmpty {
            return "\(hookName)\(statusTag) · \(String(cmd.prefix(60)))"
        }
        if let ctx = context, !ctx.isEmpty {
            return "\(hookName)\(statusTag) · +\(ctx.count) chars"
        }
        return hookName + statusTag
    }
}
