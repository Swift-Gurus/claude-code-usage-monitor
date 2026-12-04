import Foundation

/**
 solid-name: CodexThreadQueries
 solid-category: service
 solid-description: Builds the SQL queries that read Codex thread rows for recent activity and for a single thread.
 */
struct CodexThreadQueries {
    private let columns = [
        "id",
        "title",
        "cwd",
        "updated_at",
        "created_at",
        "COALESCE(model, '') AS model",
        "COALESCE(tokens_used, 0) AS tokens_used"
    ]

    func recentThreads() -> SQLQuery {
        SQLQuery(select: columns, from: "threads", where: "archived = 0 AND updated_at >= ?", orderBy: "updated_at DESC", limit: nil)
    }

    func thread() -> SQLQuery {
        SQLQuery(select: columns, from: "threads", where: "id = ?", orderBy: nil, limit: 1)
    }
}
