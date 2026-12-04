@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: JSONObjectTests
 solid-category: unit-test
 solid-description: Verifies decoding, reading, rendering and formatting keep an absent JSON object distinct from an empty one.
 */
@Suite("JSON object presence")
struct JSONObjectTests {
    private let sut = JSONObjectSUT()

    @Test("Decoder returns the fields of a JSON object")
    func decodesObject() {
        let object = sut.decoded(#"{"output":"x","count":2}"#)

        #expect(object?.fields["output"] as? String == "x")
        #expect(object?.fields.count == 2)
    }

    @Test("Decoder returns an empty object for empty braces, not nil")
    func decodesEmptyObject() {
        let object = sut.decoded("{}")

        #expect(object != nil)
        #expect(object?.fields.isEmpty == true)
    }

    @Test("Decoder returns nil for absent, invalid or non object text")
    func decodesNothing() {
        #expect(sut.decoded(nil) == nil)
        #expect(sut.decoded("not json") == nil)
        #expect(sut.decoded("[1,2]") == nil)
        #expect(sut.decoded(#""text""#) == nil)
    }

    @Test("Reader returns the fields of a JSON file")
    func readsObject() throws {
        defer { sut.remove() }

        let object = try sut.read(fileContaining: #"{"a":1}"#)

        #expect(object?.fields["a"] as? Int == 1)
    }

    @Test("Reader returns an empty object for an empty JSON file object, not nil")
    func readsEmptyObject() throws {
        defer { sut.remove() }

        let object = try sut.read(fileContaining: "{}")

        #expect(object != nil)
        #expect(object?.fields.isEmpty == true)
    }

    @Test("Reader returns nil for a missing, invalid or non object file")
    func readsNothing() throws {
        defer { sut.remove() }

        #expect(try sut.read(fileContaining: nil) == nil)
        #expect(try sut.read(fileContaining: "oops") == nil)
        #expect(try sut.read(fileContaining: "[1]") == nil)
    }

    @Test("Renderer lists metadata sorted by key")
    func rendersSorted() {
        let text = sut.rendered(["b": 2, "a": "x"])

        #expect(text == "a: x\nb: 2")
    }

    @Test("Renderer returns nil for absent and empty metadata")
    func rendersNothing() {
        #expect(sut.renderedWithoutMetadata() == nil)
        #expect(sut.rendered([:]) == nil)
    }

    @Test("Formatter returns nil without raw text")
    func formatsNothing() {
        #expect(sut.formatted(raw: nil, object: ["output": "x"]) == nil)
        #expect(sut.formatted(raw: "  ", object: ["output": "x"]) == nil)
    }

    @Test("Formatter returns the trimmed raw text when there is no decoded object")
    func formatsRawWithoutObject() {
        #expect(sut.formattedWithoutObject(raw: " raw ") == "raw")
    }

    @Test("Formatter treats an empty decoded object like one without output or metadata")
    func formatsRawWithEmptyObject() {
        #expect(sut.formatted(raw: " raw ", object: [:]) == "raw")
    }

    @Test("Formatter prefers the output text")
    func formatsOutput() {
        #expect(sut.formatted(raw: "raw", object: ["output": " out ", "metadata": ["k": "v"]]) == "out")
    }

    @Test("Formatter appends metadata to an empty output")
    func formatsMetadataOnly() {
        #expect(sut.formatted(raw: "raw", object: ["metadata": ["k": "v"]]) == "k: v")
        #expect(sut.formatted(raw: "raw", object: ["output": "", "metadata": ["k": "v"]]) == "k: v")
    }

    @Test("Formatter keeps a whitespace output in front of the metadata")
    func formatsWhitespaceOutputWithMetadata() {
        #expect(sut.formatted(raw: "raw", object: ["output": "  ", "metadata": ["k": "v"]]) == "  \n\nk: v")
    }

    @Test("Formatter falls back to raw text when metadata is empty or not an object")
    func formatsEmptyMetadata() {
        #expect(sut.formatted(raw: "raw", object: ["metadata": [String: Any]()]) == "raw")
        #expect(sut.formatted(raw: "raw", object: ["metadata": "text"]) == "raw")
    }
}
