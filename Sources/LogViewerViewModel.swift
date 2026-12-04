import Foundation

/**
 solid-name: LogViewerViewModel
 solid-category: viewmodel
 solid-stack: [structured-concurrency]
 solid-description: Manages log messages, task state, and view lifecycle for the log viewer.
 */
@Observable
final class LogViewerViewModel: LogViewerState {
    private(set) var messages: [LogMessage] = []
    private(set) var displayedMessages: [LogMessage] = []
    private(set) var isLoading = true
    private(set) var taskList: [TaskListItem] = []
    private(set) var completedTaskCount = 0
    private(set) var toolResultLookup: [String: String] = [:]
    private(set) var pendingPrompt: LogToolCall?
    private(set) var sessionStats = SessionStats()

    private let location: LogFileLocating
    private let snapshots: LogSnapshotLoading
    private let roleLabeler: LogRoleLabeling
    private let lifecycle: LogViewLifecycleRunning

    var fileURL: URL {
        location.fileURL
    }

    init(
        location: LogFileLocating,
        snapshots: LogSnapshotLoading,
        roleLabeler: LogRoleLabeling,
        lifecycle: LogViewLifecycleRunning
    ) {
        self.location = location
        self.snapshots = snapshots
        self.roleLabeler = roleLabeler
        self.lifecycle = lifecycle
    }

    func roleLabel(_ msg: LogMessage) -> String {
        roleLabeler.roleLabel(msg)
    }

    private func apply(_ snapshot: LogSnapshot) {
        messages = snapshot.messages
        displayedMessages = snapshot.derived.displayedMessages
        taskList = snapshot.derived.taskList
        completedTaskCount = snapshot.derived.completedTaskCount
        toolResultLookup = snapshot.derived.toolResultLookup
        pendingPrompt = snapshot.derived.pendingPrompt
        sessionStats = snapshot.derived.sessionStats
    }
}

extension LogViewerViewModel: LogViewerActions {
    func loadMessages() async {
        if let snapshot = await snapshots.loadChanges(at: fileURL) {
            apply(snapshot)
        }
        // 6. loading state managing
        isLoading = false
    }

    func startViewLifecycle(bridge: TTYBridge?) async {
        await lifecycle.run(bridge: bridge) { [weak self] in
            await self?.loadMessages()
        }
    }

    func send(_ text: String, via bridge: TTYBridge?) {
        bridge?.send(text.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
