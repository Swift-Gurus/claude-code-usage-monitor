import CoreServices
import Foundation

/**
 solid-name: FSEventDirectoryWatcher
 solid-category: service
 solid-description: Watches existing directories with an FSEvents stream and reports changes on the next main run loop iteration to avoid
   re-entrant layout cycles.
 */
final class FSEventDirectoryWatcher: DirectoryWatching {
    private var stream: FSEventStreamRef?
    private let onChange: () -> Void

    init(onChange: @escaping () -> Void) {
        self.onChange = onChange
    }

    func watch(paths: [String]) {
        stopWatching()
        guard !paths.isEmpty else {
            return
        }

        var context = FSEventStreamContext()
        context.info = Unmanaged.passUnretained(self).toOpaque()

        let callback: FSEventStreamCallback = { _, info, _, _, _, _ in
            guard let info else {
                return
            }
            let watcher = Unmanaged<FSEventDirectoryWatcher>.fromOpaque(info).takeUnretainedValue()
            // Defer to next run loop iteration to avoid re-entrant layout cycles
            // when SwiftUI's NSHostingView is mid-display-cycle
            DispatchQueue.main.async {
                watcher.onChange()
            }
        }

        guard let newStream = FSEventStreamCreate(
            nil,
            callback,
            &context,
            paths as CFArray,
            FSEventStreamEventId(kFSEventStreamEventIdSinceNow),
            2.0, // 2s latency — batches rapid writes to reduce reload frequency
            UInt32(kFSEventStreamCreateFlagUseCFTypes | kFSEventStreamCreateFlagFileEvents)
        ) else { return }

        stream = newStream
        FSEventStreamSetDispatchQueue(newStream, .main)
        FSEventStreamStart(newStream)
    }

    func stopWatching() {
        guard let stream else {
            return
        }
        FSEventStreamStop(stream)
        FSEventStreamInvalidate(stream)
        FSEventStreamRelease(stream)
        self.stream = nil
    }

    deinit {
        stopWatching()
    }
}
