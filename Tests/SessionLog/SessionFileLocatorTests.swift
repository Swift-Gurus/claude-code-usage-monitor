@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Session File Locator")
struct SessionFileLocatorTests {
    private let directories = IsolatedTemporaryDirectoryProvider()
    private let locator = SessionFileLocator(logURLResolver: LogURLResolverFactory().makeResolver())

    @Test("Locator returns a JSONL file as is")
    func returnsJSONLFileAsIs() throws {
        try directories.withDirectory { root in
            let file = try SessionLogFixtureDirectory(root: root).writeFile(named: "a.jsonl", lines: ["{}"])

            #expect(locator.locateSessionFile(at: file) == file)
        }
    }

    @Test("Locator picks the most recently modified JSONL in a folder")
    func picksNewestJSONLInFolder() throws {
        try directories.withDirectory { root in
            let fixture = SessionLogFixtureDirectory(root: root)
            try fixture.writeFile(named: "old.jsonl", lines: ["{}"], modified: Date(timeIntervalSince1970: 1_000))
            let newest = try fixture.writeFile(
                named: "new.jsonl",
                lines: ["{}"],
                modified: Date(timeIntervalSince1970: 2_000)
            )

            #expect(locator.locateSessionFile(at: root)?.lastPathComponent == newest.lastPathComponent)
        }
    }

    @Test("Locator rejects a file that is not JSONL")
    func rejectsNonJSONLFile() throws {
        try directories.withDirectory { root in
            let file = try SessionLogFixtureDirectory(root: root).writeFile(named: "a.txt", lines: ["x"])

            #expect(locator.locateSessionFile(at: file) == nil)
        }
    }

    @Test("Locator rejects an empty folder")
    func rejectsEmptyFolder() throws {
        try directories.withDirectory { root in
            #expect(locator.locateSessionFile(at: root) == nil)
        }
    }
}
