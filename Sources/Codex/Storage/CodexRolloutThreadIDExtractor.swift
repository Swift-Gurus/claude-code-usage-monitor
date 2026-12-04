import Foundation

/**
 solid-name: CodexRolloutThreadIDExtracting
 solid-category: abstraction
 solid-description: Contract for reading the thread identifier out of a rollout file location.
 */
protocol CodexRolloutThreadIDExtracting {
    func threadID(from url: URL) -> String
}

/**
 solid-name: CodexRolloutThreadIDExtractor
 solid-category: service
 solid-description: Reads the thread identifier from the last five dash separated segments of a rollout file name.
 */
struct CodexRolloutThreadIDExtractor: CodexRolloutThreadIDExtracting {
    func threadID(from url: URL) -> String {
        let name = url.deletingPathExtension().lastPathComponent
        return name.split(separator: "-").suffix(5).joined(separator: "-")
    }
}
