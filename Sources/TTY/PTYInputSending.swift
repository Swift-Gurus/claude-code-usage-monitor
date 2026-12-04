import Foundation

/**
 solid-name: PTYInputSending
 solid-category: abstraction
 solid-description: Contract for sending user input to the terminal of a child process, either as a submitted prompt or as raw text.
 */
protocol PTYInputSending {
    func send(_ text: String, fd: Int32, childPID: Int)
    func sendRaw(_ text: String, fd: Int32, childPID: Int)
}
