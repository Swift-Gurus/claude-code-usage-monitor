import Foundation

/// Spawns a Claude Code session under a hidden PTY for bidirectional communication.
/// Reads from the master fd to detect activity (triggering JSONL reloads).
/// Writes to the master fd to send user prompts.
public final class TTYBridge {
    private var session: PTYSession?
    private let starter: PTYSessionStarting

    public var isAttached: Bool {
        session?.isAttached ?? false
    }

    public var childPID: Int {
        session?.childPID ?? 0
    }

    /// Called on the main queue when the PTY has output (Claude is responding).
    public var onActivity: (() -> Void)?

    /// Called on the main queue when the child process exits.
    public var onExit: ((Int32) -> Void)?

    init(starter: PTYSessionStarting) {
        self.starter = starter
    }

    // MARK: - Lifecycle

    /// Spawn a fresh `claude` session under a hidden PTY.
    @discardableResult
    public func spawn(workingDir: String) -> Bool {
        spawnProcess(arguments: [], workingDir: workingDir)
    }

    /// Spawn `claude --resume <sessionID>` under a hidden PTY.
    @discardableResult
    public func spawn(sessionID: String, workingDir: String) -> Bool {
        spawnProcess(arguments: ["--resume", sessionID], workingDir: workingDir)
    }

    private func spawnProcess(arguments: [String], workingDir: String) -> Bool {
        guard !isAttached else {
            return true
        }
        session = starter.start(
            arguments: arguments,
            workingDir: workingDir,
            onActivity: { [weak self] in self?.onActivity?() },
            onExit: { [weak self] status in self?.onExit?(status) }
        )
        return session != nil
    }

    /// Stop the child process and clean up.
    public func detach() {
        session?.stop()
        session = nil
    }

    // MARK: - Communication

    /// Send text to Claude's stdin via the PTY master fd.
    /// Types each character individually then sends carriage return to submit
    /// (Claude's TUI uses raw terminal mode, not line-buffered).
    public func send(_ text: String) {
        session?.send(text)
    }

    /// Send a raw string without appending newline (for permission responses like "y").
    public func sendRaw(_ text: String) {
        session?.sendRaw(text)
    }

    deinit {
        detach()
    }
}
