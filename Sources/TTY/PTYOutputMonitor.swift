import Darwin
import Foundation

/**
 solid-name: PTYOutputMonitor
 solid-category: service
 solid-description: Reads the output of a pseudo terminal on a utility queue, answers the first trust folder prompt with a carriage return and
   reports other output as activity on the main queue. The descriptor is closed when the source is cancelled.
 */
struct PTYOutputMonitor: PTYOutputMonitoring {
    private let detector: TrustPromptDetecting
    private let writer: PTYWriting
    private let logger: DebugLogging
    private let bufferSize: Int

    init(detector: TrustPromptDetecting, writer: PTYWriting, logger: DebugLogging, bufferSize: Int) {
        self.detector = detector
        self.writer = writer
        self.logger = logger
        self.bufferSize = bufferSize
    }

    func startMonitoring(fd: Int32, onActivity: @escaping () -> Void) -> DispatchSourceRead {
        var trustHandled = false
        let source = DispatchSource.makeReadSource(fileDescriptor: fd, queue: .global(qos: .utility))
        source.setEventHandler {
            var buffer = [UInt8](repeating: 0, count: bufferSize)
            let count = read(fd, &buffer, buffer.count)
            guard count > 0 else {
                return
            }

            let output = String(bytes: buffer[0 ..< count], encoding: .utf8) ?? ""
            logger.log("read \(count)b: \(output.prefix(200).debugDescription)")

            // Auto-respond to "trust this folder" prompt
            if !trustHandled {
                trustHandled = true
                if detector.isTrustPrompt(output) {
                    writer.write(Data("\r".utf8), to: fd)
                    logger.log("auto-responded to trust prompt")
                    return
                }
            }
            DispatchQueue.main.async(execute: onActivity)
        }
        source.setCancelHandler {
            close(fd)
        }
        source.resume()
        return source
    }
}
