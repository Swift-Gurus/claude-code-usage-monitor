import Foundation

/**
 solid-name: CodexStateThreadMapping
 solid-category: abstraction
 solid-description: Contract for mapping a stored Codex thread row into an indexed thread.
 */
protocol CodexStateThreadMapping {
    func thread(from row: CodexThreadRow) -> CodexStateThread?
}

/**
 solid-name: CodexStateThreadMapper
 solid-category: service
 solid-description: Maps a Codex thread row into an indexed thread with dates, rejecting rows without an identifier or working directory.
 */
struct CodexStateThreadMapper: CodexStateThreadMapping {
    func thread(from row: CodexThreadRow) -> CodexStateThread? {
        guard !row.id.isEmpty, !row.cwd.isEmpty else {
            return nil
        }
        return CodexStateThread(
            id: row.id,
            title: row.title,
            cwd: row.cwd,
            model: row.model,
            updatedAt: Date(timeIntervalSince1970: row.updatedAt),
            createdAt: Date(timeIntervalSince1970: row.createdAt),
            tokensUsed: row.tokensUsed
        )
    }
}
