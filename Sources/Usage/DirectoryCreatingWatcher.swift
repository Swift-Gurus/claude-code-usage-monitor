import Foundation

/**
 solid-name: DirectoryCreatingWatcher
 solid-category: decorator
 solid-description: Decorates a directory watcher so every watched directory exists first, because FSEvents can only watch existing paths.
 */
struct DirectoryCreatingWatcher: DirectoryWatching {
    private let base: DirectoryWatching
    private let fileSystem: FileSystemProviding

    init(base: DirectoryWatching, fileSystem: FileSystemProviding) {
        self.base = base
        self.fileSystem = fileSystem
    }

    func watch(paths: [String]) {
        for path in paths {
            try? fileSystem.createDirectory(at: URL(fileURLWithPath: path), withIntermediateDirectories: true, attributes: [:])
        }
        base.watch(paths: paths)
    }

    func stopWatching() {
        base.stopWatching()
    }
}
