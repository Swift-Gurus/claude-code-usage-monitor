import Foundation

/**
 solid-name: TTYBridgeFactory
 solid-category: factory
 solid-description: Builds a TTY bridge that launches the Homebrew claude executable in a 200 by 50 pseudo terminal, with the Claude nesting
   detection variables removed from the child environment.
 */
struct TTYBridgeFactory {
    private let executablePath = "/opt/homebrew/bin/claude"
    private let removedEnvironmentKeys = ["CLAUDECODE", "CLAUDE_CODE_ENTRYPOINT"]
    private let submitDelayMicroseconds: UInt32 = 50_000
    private let readBufferSize = 8_192

    func makeBridge(logger: DebugLogging) -> TTYBridge {
        let writer = PTYWriter()
        let sender = PTYInputSender(writer: writer, logger: logger, submitDelayMicroseconds: submitDelayMicroseconds)
        let starter = PTYSessionStarter(
            opener: PTYOpener(columns: 200, rows: 50),
            launcher: ClaudeProcessLauncher(executablePath: executablePath, removedEnvironmentKeys: removedEnvironmentKeys),
            monitor: PTYOutputMonitor(
                detector: TrustPromptDetector(),
                writer: writer,
                logger: logger,
                bufferSize: readBufferSize
            ),
            sender: sender,
            logger: logger
        )
        return TTYBridge(starter: starter)
    }
}
