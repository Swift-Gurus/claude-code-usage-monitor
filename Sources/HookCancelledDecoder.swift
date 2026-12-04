/**
 solid-name: HookCancelledDecoder
 solid-category: service
 solid-description: Decodes a cancelled hook attachment into a chip carrying the cancellation message and duration.
 */
struct HookCancelledDecoder: HookAttachmentDecoding {
    func hookData(from att: [String: Any]) -> HookToolData {
        let header = HookAttachmentHeader(attachment: att)
        return HookToolData(
            hookEvent: header.hookEvent,
            hookName: header.hookName,
            command: att["command"] as? String ?? "",
            toolUseID: header.toolUseID,
            durationMs: att["durationMs"] as? Int,
            errorMessage: "Cancelled",
            context: nil,
            stdout: nil,
            stderr: nil,
            exitCode: nil,
            status: .cancelled
        )
    }
}
