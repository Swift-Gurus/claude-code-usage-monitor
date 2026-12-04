/**
 solid-name: BashToolDecoder
 solid-category: service
 solid-description: Decodes the input of command tools into bash tool data, preferring the cmd field over the command field.
 */
struct BashToolDecoder: ToolDataDecoding {
    func decode(_ input: ToolInput) -> ToolData {
        let cmd = input.string("cmd")
        return .bash(BashToolData(
            command: cmd.isEmpty ? input.string("command") : cmd,
            description: input.string("description"),
            timeout: input.int("timeout")
        ))
    }
}
