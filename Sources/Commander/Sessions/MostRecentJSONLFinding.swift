import Foundation

/**
 solid-name: MostRecentJSONLFinding
 solid-category: abstraction
 solid-description: Contract for finding the most recently modified transcript of a project directory.
 */
protocol MostRecentJSONLFinding {
    func mostRecentJSONL(in dir: URL) -> (URL, String)?
}

/**
 solid-name: MostRecentJSONLFinder
 solid-category: service
 solid-description: Finds the most recently modified top level .jsonl file in a project directory and its session ID.
 */
struct MostRecentJSONLFinder: MostRecentJSONLFinding {
    private let fileSystem: FileSystemProviding

    init(fileSystem: FileSystemProviding) {
        self.fileSystem = fileSystem
    }

    func mostRecentJSONL(in dir: URL) -> (URL, String)? {
        guard let files = try? fileSystem.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: [.contentModificationDateKey]
        ) else { return nil }

        var best: (URL, Date)?
        for file in files where file.pathExtension == "jsonl" {
            let mod = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?
                .contentModificationDate ?? .distantPast
            if best.map({ mod > $0.1 }) ?? true {
                best = (file, mod)
            }
        }

        guard let (url, _) = best else {
            return nil
        }
        return (url, url.deletingPathExtension().lastPathComponent)
    }
}
