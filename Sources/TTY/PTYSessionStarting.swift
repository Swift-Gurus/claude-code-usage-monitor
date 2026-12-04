import Foundation

/**
 solid-name: PTYSessionStarting
 solid-category: abstraction
 solid-description: Contract for starting a Claude process under a hidden pseudo terminal. Activity and exit are reported on the main queue.
 */
protocol PTYSessionStarting {
    func start(
        arguments: [String],
        workingDir: String,
        onActivity: @escaping () -> Void,
        onExit: @escaping (Int32) -> Void
    ) -> PTYSession?
}
