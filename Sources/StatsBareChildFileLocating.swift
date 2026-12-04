import Foundation

/**
 solid-name: StatsBareChildFileLocating
 solid-category: abstraction
 solid-description: Contract for finding the transcript files of the bare child sessions of a parent session. Stats only need each matching
   transcript URL, not the fully calculated subagent model and cost details.
 */
protocol StatsBareChildFileLocating {
    func files(parentSessionID: String, in projectDir: URL) -> [URL]
}
