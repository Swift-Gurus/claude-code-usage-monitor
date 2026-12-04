@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: PairedHookSessionFinder
 solid-category: test-fixture
 solid-description: Searches local subagent transcripts for a message holding both a start and a complete hook chip.
 */
struct PairedHookSessionFinder {
    let projectsPath: String
    private let fileManager = FileManager.default

    var projectsExist: Bool {
        fileManager.enumerator(atPath: projectsPath) != nil
    }

    func find() -> PairedHookSession? {
        let parser = ClaudeLogParserFactory().makeParser()
        let relativePaths = fileManager.enumerator(atPath: projectsPath)?.compactMap { $0 as? String } ?? []
        let candidates = relativePaths.filter { $0.hasSuffix(".jsonl") && $0.contains("/subagents/") }
        for relative in candidates {
            let full = "\(projectsPath)/\(relative)"
            let messages = parser.parseMessages(at: URL(fileURLWithPath: full))
            if let tally = messages.map(HookChipTally.init).first(where: \.isPaired) {
                return PairedHookSession(path: full, tally: tally)
            }
        }
        return nil
    }
}
