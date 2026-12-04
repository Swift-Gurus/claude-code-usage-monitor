/**
 solid-name: HookBlockingErrorDecoder
 solid-category: service
 solid-description: Decodes a blocking error hook attachment, reading the command, message and exit code of its nested error.
 */
struct HookBlockingErrorDecoder: HookAttachmentDecoding {
    func hookData(from att: [String: Any]) -> HookToolData {
        let header = HookAttachmentHeader(attachment: att)
        let blocking = att["blockingError"] as? [String: Any] ?? [:]
        return HookToolData(
            hookEvent: header.hookEvent,
            hookName: header.hookName,
            command: blocking["command"] as? String ?? att["command"] as? String ?? "",
            toolUseID: header.toolUseID,
            durationMs: att["durationMs"] as? Int,
            errorMessage: blocking["blockingError"] as? String,
            context: nil,
            stdout: nil,
            stderr: nil,
            exitCode: blocking["exitCode"] as? Int,
            status: .blockingError
        )
    }
}
