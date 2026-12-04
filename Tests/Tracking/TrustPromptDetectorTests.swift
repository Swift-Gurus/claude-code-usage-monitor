@testable import ClaudeUsageBarLib
import Testing

@Suite("Trust prompt detection")
struct TrustPromptDetectorTests {
    private let sut = TrustPromptDetector()

    @Test("Recognizes the word trust")
    func trustWord() {
        #expect(sut.isTrustPrompt("Do you trust the files in this folder?"))
    }

    @Test("Recognizes the confirmation option")
    func confirmationOption() {
        #expect(sut.isTrustPrompt("1. Yes, proceed"))
    }

    @Test("Ignores other output")
    func otherOutput() {
        #expect(!sut.isTrustPrompt("Welcome back"))
    }
}
