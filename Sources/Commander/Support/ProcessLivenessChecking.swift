import Foundation

/**
 solid-name: ProcessLivenessChecking
 solid-category: abstraction
 solid-description: Contract for checking whether an OS process is still alive. Isolates the POSIX kill() system call behind an injectable
   boundary for testability.
 */
protocol ProcessLivenessChecking {
    func isAlive(pid: Int32) -> Bool
}

/**
 solid-name: POSIXProcessChecker
 solid-category: service
 solid-description: Boundary adapter wrapping the POSIX kill(pid, 0) global function to check process liveness. Encapsulates the system call
   behind the ProcessLivenessChecking protocol.
 */
struct POSIXProcessChecker: ProcessLivenessChecking {
    func isAlive(pid: Int32) -> Bool {
        kill(pid, 0) == 0
    }
}
