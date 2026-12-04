import Foundation

/**
 solid-name: UsageDataSUTProvider
 solid-category: test-fixture
 solid-description: Supplies a UsageDataSUT over an isolated temporary directory that is removed after each scenario.
 */
struct UsageDataSUTProvider {
    private let directories = IsolatedTemporaryDirectoryProvider()

    func withSUT(perform: (UsageDataSUT) throws -> Void) throws {
        try directories.withDirectory { root in
            try perform(UsageDataSUT(fixture: UsageDataFixtureDirectory(root: root)))
        }
    }
}
