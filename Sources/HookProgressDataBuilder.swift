/**
 solid-name: HookProgressDataBuilding
 solid-category: abstraction
 solid-description: Contract for building a started hook chip from a hook progress line.
 */
protocol HookProgressDataBuilding {
    func progressHookData(from raw: [String: Any]) -> HookToolData
}

/**
 solid-name: HookProgressDataBuilder
 solid-category: service
 solid-description: Builds a started hook chip from the data of a hook progress line.
 */
struct HookProgressDataBuilder: HookProgressDataBuilding {
    func progressHookData(from raw: [String: Any]) -> HookToolData {
        let data = raw["data"] as? [String: Any] ?? [:]
        return HookToolData(
            hookEvent: data["hookEvent"] as? String ?? "",
            hookName: data["hookName"] as? String ?? "",
            command: data["command"] as? String ?? "",
            toolUseID: raw["toolUseID"] as? String ?? "",
            status: .progress
        )
    }
}
