@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CurrentDateProviderStub
 solid-category: test-double
 solid-description: Supplies a fixed current date.
 */
struct CurrentDateProviderStub: CurrentDateProviding {
    let date: Date

    func currentDate() -> Date {
        date
    }
}
