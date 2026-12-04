@testable import ClaudeUsageBarLib
import Testing

@Suite("SessionPathEncoder")
struct SessionPathEncoderTests {
    private let encoder = SessionPathEncoderAdapter()

    @Test("Encodes slashes to dashes")
    func encodesSlashes() {
        #expect(encoder.encodeProjectPath("/Users/foo/bar") == "-Users-foo-bar")
    }

    @Test("Encodes dots to dashes")
    func encodesDots() {
        #expect(encoder.encodeProjectPath(".hidden") == "-hidden")
    }

    @Test("Encodes underscores to dashes")
    func encodesUnderscores() {
        #expect(encoder.encodeProjectPath("my_project") == "my-project")
    }

    @Test("Encodes all special characters together")
    func encodesAll() {
        #expect(encoder.encodeProjectPath("/Users/foo/.ai_rules") == "-Users-foo--ai-rules")
    }

    @Test("Empty string stays empty")
    func emptyString() {
        #expect(encoder.encodeProjectPath("").isEmpty)
    }

    @Test("Plain alphanumeric unchanged")
    func plainText() {
        #expect(encoder.encodeProjectPath("myproject") == "myproject")
    }
}
