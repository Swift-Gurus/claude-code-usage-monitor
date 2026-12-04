@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: FileSystemProvidingTests
 solid-category: unit-test
 solid-description: Verifies the FileManager file system provider lists and creates folders the same with or without resource keys and attributes.
 */
@Suite("FileSystemProviding on FileManager")
struct FileSystemProvidingTests {
    private let sut = FileSystemSUT()

    @Test("Lists the same files with and without resource keys")
    func listsSameFiles() throws {
        try sut.prepare()
        defer { sut.remove() }

        let withoutKeys = try sut.listedNames(keys: [])
        let withKeys = try sut.listedNames(keys: [.contentModificationDateKey])

        #expect(withoutKeys == ["a.txt", "b.txt"])
        #expect(withKeys == withoutKeys)
    }

    @Test("Lists the same files with options and with or without resource keys")
    func listsSameFilesWithOptions() throws {
        try sut.prepare()
        defer { sut.remove() }

        let withoutKeys = try sut.listedNamesWithOptions(keys: [])
        let withKeys = try sut.listedNamesWithOptions(keys: [.contentModificationDateKey])

        #expect(withoutKeys == ["a.txt", "b.txt"])
        #expect(withKeys == withoutKeys)
    }

    @Test("Creates a folder with its intermediate folders and no attributes")
    func createsFolder() throws {
        try sut.prepare()
        defer { sut.remove() }

        #expect(try sut.createFolder(named: "x/y/z"))
    }

    @Test("Creating a folder that exists succeeds")
    func createsExistingFolder() throws {
        try sut.prepare()
        defer { sut.remove() }

        #expect(try sut.createFolder(named: "x"))
        #expect(try sut.createFolder(named: "x"))
    }
}
