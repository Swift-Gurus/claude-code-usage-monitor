@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: CodexThreadStoreSUT
 solid-category: test-fixture
 solid-description: Prepares the production SQLite thread store over a temporary Codex state database with sample threads.
 */
struct CodexThreadStoreSUT {
    let fixture: CodexHomeFixture
    let sql = CodexStateSQL()

    func prepareSampleDatabase() throws {
        try fixture.createStateDatabase(statements: sql.schema + [
            sql.thread(CodexThreadSeed(id: "t1", cwd: "/a", updatedAt: 1_000, title: "One")),
            sql.thread(CodexThreadSeed(id: "t2", cwd: "/b", updatedAt: 2_000, model: nil, tokens: nil)),
            sql.thread(CodexThreadSeed(id: "t3", cwd: "", updatedAt: 3_000)),
            sql.thread(CodexThreadSeed(id: "t4", cwd: "/d", updatedAt: 4_000, archived: 1)),
            sql.edge(parent: "t1", child: "c1"),
            sql.edge(parent: "t1", child: "c2"),
            sql.edge(parent: "t2", child: "c3")
        ])
    }

    func makeStore() -> CodexThreadReading {
        CodexSessionRepositoryFactory().makeThreadStore(paths: fixture.paths)
    }
}
