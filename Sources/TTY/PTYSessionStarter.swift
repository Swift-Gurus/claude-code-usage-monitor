import Foundation

/**
 solid-name: PTYSessionStarter
 solid-category: service
 solid-description: Opens a pseudo terminal, launches Claude on it, watches its output and reports the exit of the process on the main queue.
 */
struct PTYSessionStarter: PTYSessionStarting {
    private let opener: PTYOpening
    private let launcher: ClaudeProcessLaunching
    private let monitor: PTYOutputMonitoring
    private let sender: PTYInputSending
    private let logger: DebugLogging

    init(
        opener: PTYOpening,
        launcher: ClaudeProcessLaunching,
        monitor: PTYOutputMonitoring,
        sender: PTYInputSending,
        logger: DebugLogging
    ) {
        self.opener = opener
        self.launcher = launcher
        self.monitor = monitor
        self.sender = sender
        self.logger = logger
    }

    func start(
        arguments: [String],
        workingDir: String,
        onActivity: @escaping () -> Void,
        onExit: @escaping (Int32) -> Void
    ) -> PTYSession? {
        guard let channel = opener.openChannel(),
              let process = launcher.launch(arguments: arguments, workingDir: workingDir, channel: channel)
        else {
            return nil
        }

        let session = PTYSession(
            terminalFD: channel.parentFD,
            process: process,
            readSource: monitor.startMonitoring(fd: channel.parentFD, onActivity: onActivity),
            sender: sender,
            logger: logger
        )
        let log = logger
        process.terminationHandler = { process in
            let status = process.terminationStatus
            log.log("process exited status=\(status) reason=\(process.terminationReason.rawValue)")
            DispatchQueue.main.async {
                onExit(status)
                session.markExited()
            }
        }
        return session
    }
}
