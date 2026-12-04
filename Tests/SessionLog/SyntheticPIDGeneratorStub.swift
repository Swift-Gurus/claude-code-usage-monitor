@testable import ClaudeUsageBarLib

/**
 solid-name: SyntheticPIDGeneratorStub
 solid-category: test-double
 solid-description: Supplies a fixed pseudo process id.
 */
struct SyntheticPIDGeneratorStub: SyntheticPIDGenerating {
    let pid: Int

    func generatePID(for _: String) -> Int {
        pid
    }
}
