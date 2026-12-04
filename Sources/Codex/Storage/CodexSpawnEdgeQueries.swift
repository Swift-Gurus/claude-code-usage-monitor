import Foundation

/**
 solid-name: CodexSpawnEdgeQueries
 solid-category: service
 solid-description: Builds the SQL queries that read the child threads spawned by a Codex thread or by any thread.
 */
struct CodexSpawnEdgeQueries {
    func childThreads() -> SQLQuery {
        SQLQuery(
            select: ["child_thread_id"],
            from: "thread_spawn_edges",
            where: "parent_thread_id = ?",
            orderBy: "rowid DESC",
            limit: nil
        )
    }

    func allChildThreads() -> SQLQuery {
        SQLQuery(select: ["child_thread_id"], from: "thread_spawn_edges", where: nil, orderBy: nil, limit: nil)
    }
}
