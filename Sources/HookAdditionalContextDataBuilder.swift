/**
 solid-name: HookAdditionalContextDataBuilding
 solid-category: abstraction
 solid-description: Contract for building a system message hook chip from an additional context attachment.
 */
protocol HookAdditionalContextDataBuilding {
    func additionalContextHookData(from att: [String: Any]) -> HookToolData
}

/**
 solid-name: HookAdditionalContextDataBuilder
 solid-category: service
 solid-description: Builds a system message hook chip whose context joins the lines of an additional context attachment.
 */
struct HookAdditionalContextDataBuilder: HookAdditionalContextDataBuilding {
    func additionalContextHookData(from att: [String: Any]) -> HookToolData {
        let header = HookAttachmentHeader(attachment: att)
        let joinedContext: String = if let arr = att["content"] as? [String] {
            arr.joined(separator: "\n")
        } else if let s = att["content"] as? String {
            s
        } else {
            ""
        }
        return HookToolData(
            hookEvent: header.hookEvent,
            hookName: header.hookName,
            command: "",
            toolUseID: header.toolUseID,
            durationMs: nil,
            errorMessage: nil,
            context: joinedContext.isEmpty ? nil : joinedContext,
            stdout: nil,
            stderr: nil,
            exitCode: nil,
            status: .systemMessage
        )
    }
}
