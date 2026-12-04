@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Terminal input sending")
struct PTYInputSenderTests {
    private let writer = PTYWriterSpy()

    private var sut: PTYInputSender {
        PTYInputSender(writer: writer, logger: NullLogger(), submitDelayMicroseconds: 0)
    }

    @Test("A prompt is written as text followed by a carriage return")
    func sendWritesTextThenReturn() {
        sut.send("hello", fd: 7, childPID: 42)

        #expect(writer.writes == [Data("hello".utf8), Data([0x0D])])
        #expect(writer.descriptors == [7, 7])
    }

    @Test("Raw text is written without a carriage return")
    func sendRawWritesOnlyText() {
        sut.sendRaw("y", fd: 7, childPID: 42)

        #expect(writer.writes == [Data("y".utf8)])
    }
}
