@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: UsageDataSUT
 solid-category: test-fixture
 solid-description: Prepares the system under test for UsageData scenarios, pairing a fixture directory with a UsageData built over it.
 */
struct UsageDataSUT {
    let fixture: UsageDataFixtureDirectory

    func makeUsageData() -> UsageData {
        makeUsageData(includeCommander: false)
    }

    func makeUsageData(includeCommander: Bool) -> UsageData {
        let targets = RootedUsageScanTargets(root: fixture.root, includeCommander: includeCommander)
        return UsageDataFactory().makeUsageData(
            accounts: [.default],
            gatherer: UsageEntryGathererFactory().makeGatherer(targets: targets, calendar: .current)
        )
    }
}
