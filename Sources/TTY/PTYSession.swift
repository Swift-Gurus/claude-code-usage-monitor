import Foundation

/**
 solid-name: PTYSession
 solid-category: model
 solid-description: A running Claude process with the parent side of its pseudo terminal and the source watching the terminal output. It sends
   input to the process, stops it and remembers whether the process is still attached.
 */
final class PTYSession {
    let terminalFD: Int32
    private(set) var isAttached = true
    private let process: Process
    private let readSource: DispatchSourceRead
    private let sender: PTYInputSending
    private let logger: DebugLogging

    var childPID: Int {
        Int(process.processIdentifier)
    }

    init(terminalFD: Int32, process: Process, readSource: DispatchSourceRead, sender: PTYInputSending, logger: DebugLogging) {
        self.terminalFD = terminalFD
        self.process = process
        self.readSource = readSource
        self.sender = sender
        self.logger = logger
        logger.log("spawned PID=\(childPID) masterFD=\(terminalFD)")
    }

    func send(_ text: String) {
        guard isAttached else {
            logger.log("send failed: isAttached=\(isAttached) masterFD=\(terminalFD)")
            return
        }
        sender.send(text, fd: terminalFD, childPID: childPID)
    }

    func sendRaw(_ text: String) {
        guard isAttached else {
            logger.log("sendRaw failed: isAttached=\(isAttached) masterFD=\(terminalFD)")
            return
        }
        sender.sendRaw(text, fd: terminalFD, childPID: childPID)
    }

    func markExited() {
        isAttached = false
    }

    func stop() {
        logger.log("detach called pid=\(childPID) running=\(process.isRunning)")
        readSource.cancel()
        if process.isRunning {
            process.terminate()
        }
        isAttached = false
    }
}
