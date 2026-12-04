import Foundation

/**
 solid-name: DesktopSessionFileLocator
 solid-category: service
 solid-description: Walks the three folder levels below the desktop sessions directory and lists the json session files found there.
 */
struct DesktopSessionFileLocator: DesktopSessionFileLocating {
    private let fileSystem: FileSystemProviding
    private let sessionsDirectory: URL

    init(fileSystem: FileSystemProviding, sessionsDirectory: URL) {
        self.fileSystem = fileSystem
        self.sessionsDirectory = sessionsDirectory
    }

    func sessionFiles() -> [URL] {
        // 3. iterating over the folders, if layout changes -> this algorythm changes as well
        children(of: sessionsDirectory)
            .flatMap(children)
            .flatMap(children)
            // 4. what is session extension, it it changes -> the algorythm changes as well.
            .filter { $0.pathExtension == "json" }
    }

    private func children(of directory: URL) -> [URL] {
        // 2. reading directory and how, if includingPropertiesForKeys: [] changes the class need to update (repeated multiple times)
        (try? fileSystem.contentsOfDirectory(at: directory, includingPropertiesForKeys: [])) ?? []
    }
}
