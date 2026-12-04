import Foundation

/**
 solid-name: CodexSessionRepositoryFactory
 solid-category: factory
 solid-description: Creates Codex paths, rollout stores and session repositories rooted at a Codex home.
 */
struct CodexSessionRepositoryFactory: CodexSessionInspectorMaking {
    private let recentThreshold: TimeInterval = 15 * 60

    func makeInspector(paths: CodexPaths) -> CodexSessionInspecting {
        makeRepository(paths: paths)
    }

    func makeDefaultPaths() -> CodexPaths {
        CodexPaths(
            homeDirectory: FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".codex")
        )
    }

    func makeRolloutStore(paths: CodexPaths) -> CodexRolloutStore {
        CodexRolloutStoreFactory().makeStore(paths: paths)
    }

    func makeRepository(paths: CodexPaths) -> CodexSessionRepository {
        let threadStore = makeThreadStore(paths: paths)
        let rolloutStore = makeRolloutStore(paths: paths)
        let merger = CodexSessionMerger()
        return CodexSessionRepository(
            paths: paths,
            threadStore: threadStore,
            rolloutStore: rolloutStore,
            sessionMerger: merger,
            activeSessionFinder: CodexActiveSessionFinder(
                threadStore: threadStore,
                rolloutStore: rolloutStore,
                sessionMerger: merger,
                recentThreshold: recentThreshold
            )
        )
    }

    func makeThreadStore(paths: CodexPaths) -> CodexSQLiteThreadStore {
        CodexSQLiteThreadStore(
            database: SQLiteDatabaseFactory().makeDatabase(path: paths.stateDatabaseURL.path),
            threadQueries: CodexThreadQueries(),
            edgeQueries: CodexSpawnEdgeQueries(),
            threadMapper: CodexStateThreadMapper()
        )
    }

    func makeDefaultRepository() -> CodexSessionRepository {
        makeRepository(paths: makeDefaultPaths())
    }
}
