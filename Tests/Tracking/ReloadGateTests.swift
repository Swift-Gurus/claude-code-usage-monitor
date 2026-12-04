@testable import ClaudeUsageBarLib
import Testing

@Suite("Reload gate")
struct ReloadGateTests {
    private let sut = ReloadGate()

    @Test("Allows the first reload")
    func firstAcquire() {
        #expect(sut.tryAcquire())
    }

    @Test("Refuses a second reload while one is queued")
    func secondAcquireRefused() {
        _ = sut.tryAcquire()

        #expect(!sut.tryAcquire())
    }

    @Test("Allows a reload again after release")
    func acquireAfterRelease() {
        _ = sut.tryAcquire()
        sut.release()

        #expect(sut.tryAcquire())
    }
}
