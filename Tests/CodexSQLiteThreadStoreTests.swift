@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: CodexSQLiteThreadStoreTests
 solid-category: unit-test
 solid-description: Verifies the thread queries, row mapping and filtering of the Codex SQLite thread store.
 */
@Suite("Codex SQLite Thread Store")
struct CodexSQLiteThreadStoreTests {
    private let directories = IsolatedTemporaryDirectoryProvider()

    @Test("Recent threads are active, have a working directory and are newest first")
    func recentThreadsAreActiveAndNewestFirst() throws {
        try withSUT { sut in
            let threads = sut.makeStore().recentThreads(updatedSince: Date(timeIntervalSince1970: 500))

            #expect(threads.map(\.id) == ["t2", "t1"])
        }
    }

    @Test("Recent threads respect the minimum date")
    func recentThreadsRespectMinimumDate() throws {
        try withSUT { sut in
            let threads = sut.makeStore().recentThreads(updatedSince: Date(timeIntervalSince1970: 1_500))

            #expect(threads.map(\.id) == ["t2"])
        }
    }

    @Test("Thread rows map to state threads with defaults")
    func threadRowsMapToStateThreads() throws {
        try withSUT { sut in
            let store = sut.makeStore()
            let first = try #require(store.thread(id: "t1"))
            let second = try #require(store.thread(id: "t2"))

            #expect(first.title == "One")
            #expect(first.cwd == "/a")
            #expect(first.model == "gpt-5")
            #expect(first.tokensUsed == 10)
            #expect(first.updatedAt == Date(timeIntervalSince1970: 1_000))
            #expect(first.createdAt == Date(timeIntervalSince1970: 900))
            #expect(second.model.isEmpty)
            #expect(second.tokensUsed == 0)
        }
    }

    @Test("Threads without a working directory or unknown ids are not returned")
    func threadsWithoutWorkingDirectoryAreNotReturned() throws {
        try withSUT { sut in
            let store = sut.makeStore()

            #expect(store.thread(id: "t3") == nil)
            #expect(store.thread(id: "missing") == nil)
        }
    }

    @Test("Child thread ids are listed newest edge first")
    func childThreadIDsAreListedNewestEdgeFirst() throws {
        try withSUT { sut in
            #expect(sut.makeStore().childThreadIDs(parentThreadID: "t1") == ["c2", "c1"])
            #expect(sut.makeStore().childThreadIDs(parentThreadID: "none").isEmpty)
        }
    }

    @Test("All child thread ids are collected into a set")
    func allChildThreadIDsAreCollected() throws {
        try withSUT { sut in
            #expect(sut.makeStore().allChildThreadIDs() == ["c1", "c2", "c3"])
        }
    }

    @Test("A missing database yields empty results")
    func missingDatabaseYieldsEmptyResults() throws {
        try directories.withDirectory { root in
            let store = CodexThreadStoreSUT(fixture: CodexHomeFixture(root: root)).makeStore()

            #expect(store.recentThreads(updatedSince: .distantPast).isEmpty)
            #expect(store.thread(id: "t1") == nil)
            #expect(store.allChildThreadIDs().isEmpty)
        }
    }

    private func withSUT(_ body: (CodexThreadStoreSUT) throws -> Void) throws {
        try directories.withDirectory { root in
            let sut = CodexThreadStoreSUT(fixture: CodexHomeFixture(root: root))
            try sut.prepareSampleDatabase()
            try body(sut)
        }
    }
}
