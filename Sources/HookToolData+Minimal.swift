extension HookToolData {
    /// A chip that only knows what fired and in which state; every optional detail is left empty.
    init(hookEvent: String, hookName: String, command: String, toolUseID: String, status: HookStatus?) {
        self.init(
            hookEvent: hookEvent,
            hookName: hookName,
            command: command,
            toolUseID: toolUseID,
            durationMs: nil,
            errorMessage: nil,
            context: nil,
            stdout: nil,
            stderr: nil,
            exitCode: nil,
            status: status
        )
    }
}
