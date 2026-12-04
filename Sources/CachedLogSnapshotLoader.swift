import Foundation

/**
 solid-name: CachedLogSnapshotLoader
 solid-category: utility
 solid-stack: [structured-concurrency]
 solid-description: Parses a log file off the main actor only when its modification date changed and derives display state from the messages.
 */
final class CachedLogSnapshotLoader: LogSnapshotLoading {
    private var lastMtime: Date?

    private let parser: LogMessageParsing
    private let fileSystem: FileSystemProviding
    private let stateBuilder: LogDerivedStateBuilding

    init(parser: LogMessageParsing, fileSystem: FileSystemProviding, stateBuilder: LogDerivedStateBuilding) {
        self.parser = parser
        self.fileSystem = fileSystem
        self.stateBuilder = stateBuilder
    }

    func loadChanges(at url: URL) async -> LogSnapshot? {
        // 2. loading message
        let cached = lastMtime
        let fs = fileSystem

        // 3. preparing the task
        let (msgs, mtime): ([LogMessage], Date?) = await Task.detached(priority: .utility) { [parser] in
            // 3. filtering
            let attrs = try? fs.attributesOfItem(atPath: url.path)
            let mtime = attrs?[.modificationDate] as? Date
            if let cached, let mtime, cached == mtime {
                return ([], mtime)
            }
            return (parser.parseMessages(at: url), mtime)
        }.value

        // 4. caching/state management
        if let mtime {
            lastMtime = mtime
        }

        // 5. filtering when to rebuild
        guard !msgs.isEmpty else {
            return nil
        }
        return LogSnapshot(messages: msgs, derived: stateBuilder.buildState(from: msgs))
    }
}
