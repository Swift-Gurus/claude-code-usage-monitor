import Foundation

/**
 solid-name: ClaudeDirectoryProvider
 solid-category: test-fixture
 solid-description: Supplies a ClaudeDirectoryFixture over an isolated temporary directory that is removed after each scenario.
 */
struct ClaudeDirectoryProvider {
    private let directories = IsolatedTemporaryDirectoryProvider()

    func withFixture(perform: (ClaudeDirectoryFixture) throws -> Void) throws {
        try directories.withDirectory { root in
            try perform(ClaudeDirectoryFixture(root: root))
        }
    }
}
