import Foundation

/**
 solid-name: RateLimitTranscriptParser
 solid-category: service
 solid-description: Finds the most recent rate_limit error in a session transcript by scanning its lines from the end.
 */
struct RateLimitTranscriptParser {
    private let resetParser: RateLimitResetTimeParser
    private let timestampParser: ISO8601DateFormatter

    init(resetParser: RateLimitResetTimeParser, timestampParser: ISO8601DateFormatter) {
        self.resetParser = resetParser
        self.timestampParser = timestampParser
    }

    /// Scan from end (most recent entries last) for rate_limit errors. Only the latest from one transcript is needed.
    func latestEvent(in content: String, sessionID: String, now: Date) -> RateLimitEvent? {
        for line in content.split(separator: "\n").reversed() {
            guard line.contains("\"rate_limit\""),
                  let lineData = line.data(using: .utf8),
                  let json = try? JSONSerialization.jsonObject(with: lineData) as? [String: Any],
                  json["error"] as? String == "rate_limit"
            else { continue }

            let ts = (json["timestamp"] as? String).flatMap { timestampParser.date(from: $0) } ?? now
            let text = messageText(in: json)
            return RateLimitEvent(
                timestamp: ts,
                message: text,
                sessionID: sessionID,
                resetsAt: resetParser.resetTimestamp(from: text, relativeTo: ts)
            )
        }
        return nil
    }

    private func messageText(in json: [String: Any]) -> String {
        guard let msg = json["message"] as? [String: Any],
              // message.content is at the top level of the message object
              let contentArr = msg["content"] as? [[String: Any]] else {
            return ""
        }
        return contentArr.compactMap { $0["text"] as? String }.joined(separator: " ")
    }
}
