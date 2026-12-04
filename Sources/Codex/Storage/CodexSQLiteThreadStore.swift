import Foundation

protocol CodexThreadReading {
    func recentThreads(updatedSince minimumDate: Date) -> [CodexStateThread]
    func thread(id: String) -> CodexStateThread?
    func childThreadIDs(parentThreadID: String) -> [String]
    func allChildThreadIDs() -> Set<String>
}

struct CodexSQLiteThreadStore: CodexThreadReading {
    private let database: SQLiteReading
    private let threadQueries: CodexThreadQueries
    private let edgeQueries: CodexSpawnEdgeQueries
    private let threadMapper: CodexStateThreadMapping

    init(
        database: SQLiteReading,
        threadQueries: CodexThreadQueries,
        edgeQueries: CodexSpawnEdgeQueries,
        threadMapper: CodexStateThreadMapping
    ) {
        self.database = database
        self.threadQueries = threadQueries
        self.edgeQueries = edgeQueries
        self.threadMapper = threadMapper
    }

    func recentThreads(updatedSince minimumDate: Date) -> [CodexStateThread] {
        database
            .fetchAll(
                CodexThreadRow.self,
                query: threadQueries.recentThreads(),
                bindings: [.int64(Int64(minimumDate.timeIntervalSince1970))]
            )
            .compactMap(threadMapper.thread)
    }

    func thread(id: String) -> CodexStateThread? {
        database
            .fetchOne(CodexThreadRow.self, query: threadQueries.thread(), bindings: [.text(id)])
            .flatMap(threadMapper.thread)
    }

    func childThreadIDs(parentThreadID: String) -> [String] {
        database
            .fetchAll(CodexSpawnEdgeRow.self, query: edgeQueries.childThreads(), bindings: [.text(parentThreadID)])
            .map(\.childThreadID)
    }

    func allChildThreadIDs() -> Set<String> {
        Set(
            database
                .fetchAll(CodexSpawnEdgeRow.self, query: edgeQueries.allChildThreads(), bindings: [])
                .map(\.childThreadID)
        )
    }
}
