import Foundation

/**
 solid-name: DirectoryWatching
 solid-category: abstraction
 solid-description: Contract for watching a set of directory paths for file changes, replacing the watched paths on each call.
 */
protocol DirectoryWatching {
    func watch(paths: [String])
    func stopWatching()
}
