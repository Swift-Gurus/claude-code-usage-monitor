/**
 solid-name: CodexHomeFixtureError
 solid-category: test-fixture
 solid-description: Describes why a temporary Codex home could not be prepared.
 */
enum CodexHomeFixtureError: Error {
    case databaseUnavailable
    case statementFailed(String)
}
