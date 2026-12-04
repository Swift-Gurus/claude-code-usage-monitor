import Foundation

/**
 solid-name: CodexRolloutLines
 solid-category: test-fixture
 solid-description: Builds Codex rollout JSONL lines for session metadata, turn context, token counts and plain events.
 */
struct CodexRolloutLines {
    func sessionMeta(at timestamp: String, cwd: String, title: String?, startedAt: String) -> String {
        let titleField = title.map { #","title":"\#($0)""# } ?? ""
        return #"{"timestamp":"\#(timestamp)","type":"session_meta","payload":{"cwd":"\#(cwd)","timestamp":"\#(startedAt)","#
            + #""source":"cli"\#(titleField)}}"#
    }

    func turnContext(at timestamp: String, model: String, cwd: String) -> String {
        #"{"timestamp":"\#(timestamp)","type":"turn_context","payload":{"model":"\#(model)","cwd":"\#(cwd)"}}"#
    }

    func tokenCount(at timestamp: String, total: Int, last: Int, window: Int, rateLimits: String?) -> String {
        let limits = rateLimits.map { #","rate_limits":\#($0)"# } ?? ""
        return #"{"timestamp":"\#(timestamp)","type":"event_msg","payload":{"type":"token_count","info":{"#
            + #""total_token_usage":{"total_tokens":\#(total),"output_tokens":7},"last_token_usage":{"total_tokens":\#(last)},"#
            + #""model_context_window":\#(window)}\#(limits)}}"#
    }

    func rateLimits(primary: Double?, secondary: Double?) -> String {
        let windows = [
            primary.map { #""primary":{"used_percent":\#($0),"resets_at":1800000000}"# },
            secondary.map { #""secondary":{"used_percent":\#($0),"resets_at":1800500000}"# }
        ].compactMap(\.self)
        return "{" + windows.joined(separator: ",") + "}"
    }

    func line(at timestamp: String?, type: String, payload: String) -> String {
        let stamp = timestamp.map { #""timestamp":"\#($0)","# } ?? ""
        return "{\(stamp)\"type\":\"\(type)\",\"payload\":\(payload)}"
    }
}
