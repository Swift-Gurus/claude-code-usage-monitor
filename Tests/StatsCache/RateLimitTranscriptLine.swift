import Foundation

/**
 solid-name: RateLimitTranscriptLine
 solid-category: test-fixture
 solid-description: Builds a rate_limit error line of a JSONL transcript from an ISO timestamp and message text.
 */
struct RateLimitTranscriptLine {
    let timestamp: String
    let text: String

    var json: String {
        #"{"error":"rate_limit","timestamp":"\#(timestamp)","message":{"content":[{"type":"text","text":"\#(text)"}]}}"#
    }
}
