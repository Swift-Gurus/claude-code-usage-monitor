import Foundation

/**
 solid-name: CodexStateSQL
 solid-category: test-fixture
 solid-description: Builds the SQL statements that create and fill a Codex state database.
 */
struct CodexStateSQL {
    var schema: [String] {
        [
            "CREATE TABLE threads (id TEXT, title TEXT, cwd TEXT, updated_at INTEGER, created_at INTEGER, model TEXT, "
                + "tokens_used INTEGER, archived INTEGER DEFAULT 0)",
            "CREATE TABLE thread_spawn_edges (parent_thread_id TEXT, child_thread_id TEXT)"
        ]
    }

    func thread(_ seed: CodexThreadSeed) -> String {
        let modelValue = seed.model.map { "'\($0)'" } ?? "NULL"
        let tokenValue = seed.tokens.map(String.init) ?? "NULL"
        let values = "'\(seed.id)', '\(seed.title)', '\(seed.cwd)', \(seed.updatedAt), \(seed.updatedAt - 100), "
            + "\(modelValue), \(tokenValue), \(seed.archived)"
        return "INSERT INTO threads VALUES (\(values))"
    }

    func edge(parent: String, child: String) -> String {
        "INSERT INTO thread_spawn_edges VALUES ('\(parent)', '\(child)')"
    }
}
