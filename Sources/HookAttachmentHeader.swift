/**
 solid-name: HookAttachmentHeader
 solid-category: model
 solid-description: Holds the event, name and tool use identifier that every hook attachment carries, where the name defaults to the event.
 */
struct HookAttachmentHeader {
    let hookEvent: String
    let hookName: String
    let toolUseID: String

    init(attachment: [String: Any]) {
        hookEvent = attachment["hookEvent"] as? String ?? ""
        hookName = attachment["hookName"] as? String ?? hookEvent
        toolUseID = attachment["toolUseID"] as? String ?? ""
    }
}
