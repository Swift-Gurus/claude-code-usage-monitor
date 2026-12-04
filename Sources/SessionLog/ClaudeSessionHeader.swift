/**
 solid-name: ClaudeSessionHeader
 solid-category: model
 solid-description: Working directory and model extracted from the header records of a Claude session file.
 */
struct ClaudeSessionHeader {
    let workingDir: String?
    let model: String

    init(records: [[String: Any]]) {
        workingDir = records
            .compactMap { $0["cwd"] as? String }
            .first { !$0.isEmpty }
        model = records
            .compactMap { ($0["message"] as? [String: Any])?["model"] as? String }
            .first { !$0.isEmpty } ?? "Claude"
    }
}
