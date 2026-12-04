import Foundation

/**
 solid-name: PTYInputSender
 solid-category: service
 solid-description: Sends a prompt as a bulk paste followed by a carriage return after a short delay so the TUI handles the paste first, and
   sends raw text such as permission answers without a newline.
 */
struct PTYInputSender: PTYInputSending {
    private let writer: PTYWriting
    private let logger: DebugLogging
    private let submitDelayMicroseconds: UInt32

    init(writer: PTYWriting, logger: DebugLogging, submitDelayMicroseconds: UInt32) {
        self.writer = writer
        self.logger = logger
        self.submitDelayMicroseconds = submitDelayMicroseconds
    }

    /// Writes the text as a bulk paste, then sends Enter separately. The TUI receives the paste as input text, then the return submits it.
    func send(_ text: String, fd: Int32, childPID: Int) {
        if let textData = text.data(using: .utf8) {
            writer.write(textData, to: fd)
        }
        usleep(submitDelayMicroseconds)
        writer.write(Data([0x0D]), to: fd)

        logger.log("send '\(text.prefix(50))' (\(text.utf8.count) chars + CR) masterFD=\(fd) childPID=\(childPID)")
    }

    func sendRaw(_ text: String, fd: Int32, childPID: Int) {
        guard let data = text.data(using: .utf8) else {
            logger.log("sendRaw failed: text is not utf8 masterFD=\(fd)")
            return
        }
        let written = writer.write(data, to: fd)
        let bytes = Array(data).map { String(format: "0x%02X", $0) }
        logger.log("sendRaw \(data.count) bytes=\(bytes) wrote=\(written) masterFD=\(fd) childPID=\(childPID)")
    }
}
