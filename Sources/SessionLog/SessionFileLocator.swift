import Foundation

/**
 solid-name: SessionFileLocator
 solid-category: service
 solid-description: Resolves a picked JSONL file to itself and a picked folder to its newest JSONL file.
 */
struct SessionFileLocator: SessionFileLocating {
    private let logURLResolver: LogURLResolving

    init(logURLResolver: LogURLResolving) {
        self.logURLResolver = logURLResolver
    }

    func locateSessionFile(at url: URL) -> URL? {
        if url.pathExtension == "jsonl" {
            return url
        }
        guard isDirectory(url) else {
            return nil
        }
        return logURLResolver.mostRecentJSONL(in: url)
    }

    private func isDirectory(_ url: URL) -> Bool {
        (try? url.resourceValues(forKeys: [.isDirectoryKey]))?.isDirectory == true
    }
}
