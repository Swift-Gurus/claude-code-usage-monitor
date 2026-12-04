/**
 solid-name: CodexThreadSeed
 solid-category: test-fixture
 solid-description: Describes one thread row to insert into a Codex state database, with sensible defaults for unimportant columns.
 */
struct CodexThreadSeed {
    let id: String
    let cwd: String
    let updatedAt: Int
    var title = "T"
    var model: String? = "gpt-5"
    var tokens: Int? = 10
    var archived = 0
}
