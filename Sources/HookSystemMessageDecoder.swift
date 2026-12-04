/**
 solid-name: HookSystemMessageDecoder
 solid-category: service
 solid-description: Decodes a system message hook attachment, keeping its non empty content as context.
 */
struct HookSystemMessageDecoder: HookAttachmentDecoding {
    func hookData(from att: [String: Any]) -> HookToolData {
        let header = HookAttachmentHeader(attachment: att)
        return HookToolData(
            hookEvent: header.hookEvent,
            hookName: header.hookName,
            command: att["command"] as? String ?? "",
            toolUseID: header.toolUseID,
            durationMs: nil,
            errorMessage: nil,
            context: (att["content"] as? String).nilIfEmpty,
            stdout: nil,
            stderr: nil,
            exitCode: nil,
            status: .systemMessage
        )
    }
}
