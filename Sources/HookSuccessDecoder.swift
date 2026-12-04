/**
 solid-name: HookAttachmentDecoding
 solid-category: abstraction
 solid-description: Contract for decoding one kind of hook attachment into a hook chip.
 */
protocol HookAttachmentDecoding {
    func hookData(from att: [String: Any]) -> HookToolData
}

/**
 solid-name: HookSuccessDecoder
 solid-category: service
 solid-description: Decodes a successful hook attachment, keeping its non empty output, exit code, duration and content.
 */
struct HookSuccessDecoder: HookAttachmentDecoding {
    func hookData(from att: [String: Any]) -> HookToolData {
        let header = HookAttachmentHeader(attachment: att)
        return HookToolData(
            hookEvent: header.hookEvent,
            hookName: header.hookName,
            command: att["command"] as? String ?? "",
            toolUseID: header.toolUseID,
            durationMs: att["durationMs"] as? Int,
            errorMessage: nil,
            context: (att["content"] as? String).nilIfEmpty,
            stdout: (att["stdout"] as? String).nilIfEmpty,
            stderr: (att["stderr"] as? String).nilIfEmpty,
            exitCode: att["exitCode"] as? Int,
            status: .success
        )
    }
}
