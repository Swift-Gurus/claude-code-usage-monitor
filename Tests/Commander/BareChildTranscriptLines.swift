import Foundation

/**
 solid-name: BareChildTranscriptLines
 solid-category: test-fixture
 solid-description: Builds the user, queue operation and AI title lines that appear in bare child session transcripts.
 */
struct BareChildTranscriptLines {
    func cliUser() -> String {
        #"{"type":"user","entrypoint":"cli","message":{"role":"user","content":"Hello"}}"#
    }

    func queueOperation(_ operation: String, sessionID: String) -> String {
        #"{"type":"queue-operation","operation":"\#(operation)","timestamp":"2026-05-12T13:52:06.384Z","sessionId":"\#(sessionID)"}"#
    }

    func aiTitle(_ title: String, sessionID: String) -> String {
        #"{"type":"ai-title","aiTitle":"\#(title)","sessionId":"\#(sessionID)"}"#
    }
}
