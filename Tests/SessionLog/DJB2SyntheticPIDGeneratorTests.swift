@testable import ClaudeUsageBarLib
import Testing

@Suite("DJB2 Synthetic PID Generator")
struct DJB2SyntheticPIDGeneratorTests {
    @Test("Generator is stable and offset into its range")
    func isStableAndOffset() {
        let generator = DJB2SyntheticPIDGenerator(offset: 3_000_000)

        let first = generator.generatePID(for: "session-1")

        #expect(first == generator.generatePID(for: "session-1"))
        #expect((3_000_000 ..< 4_000_000).contains(first))
    }

    @Test("Generator matches the Codex agent range algorithm")
    func matchesCodexAlgorithm() {
        let codexGenerator = DJB2SyntheticPIDGenerator(offset: 2_000_000)

        #expect(codexGenerator.generatePID(for: "abc") == 2_000_000 + abs(193_485_963 % 1_000_000))
    }
}
