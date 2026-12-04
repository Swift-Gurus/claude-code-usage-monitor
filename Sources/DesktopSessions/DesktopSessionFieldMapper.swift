import Foundation

/**
 solid-name: DesktopSessionFieldMapper
 solid-category: service
 solid-description: Maps the fields of a desktop session file to a DesktopSession. Archived sessions and sessions without a cli session id or
   working directory are ignored, and the last activity time is converted from milliseconds to a date.
 */
struct DesktopSessionFieldMapper: DesktopSessionMapping {
    func makeSession(from json: [String: Any]) -> DesktopSession? {
        // 7. parsing mapping the values, if any of the field changes, the class weill have to change
        guard json["isArchived"] as? Bool != true,
              let cliSessionID = json["cliSessionId"] as? String, !cliSessionID.isEmpty,
              let cwd = json["cwd"] as? String, !cwd.isEmpty
        else {
            return nil
        }
        let lastActivityMs = json["lastActivityAt"] as? Double ?? 0
        // 8. formatting last activity into secons, if we need ours days -> change here
        return DesktopSession(
            cliSessionID: cliSessionID,
            cwd: cwd,
            originCwd: json["originCwd"] as? String ?? cwd,
            model: json["model"] as? String ?? "",
            title: json["title"] as? String ?? "",
            worktreeName: json["worktreeName"] as? String ?? "",
            branch: json["branch"] as? String ?? "",
            lastActivityAt: Date(timeIntervalSince1970: lastActivityMs / 1_000)
        )
    }
}
