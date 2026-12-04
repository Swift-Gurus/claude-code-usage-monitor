import Foundation

/**
 solid-name: UsageDayCollector
 solid-category: crud
 solid-description: Collects the entries, model histories and subagent stats of one day directory by combining the .dat, .models, .subagents.json
   and PID metadata readers.
 */
struct UsageDayCollector {
    private let metadataReader: PIDMetadataReader
    private let datReader: DatFileReader
    private let transitionReader: ModelTransitionReader
    private let subagentReader: SubagentStatsReader

    init(
        metadataReader: PIDMetadataReader,
        datReader: DatFileReader,
        transitionReader: ModelTransitionReader,
        subagentReader: SubagentStatsReader
    ) {
        self.metadataReader = metadataReader
        self.datReader = datReader
        self.transitionReader = transitionReader
        self.subagentReader = subagentReader
    }

    func collect(_ directory: UsageDayDirectory, source: AgentSource, accountID: UUID) -> CollectedEntries {
        let context = DatEntryContext(
            day: directory.day,
            source: source,
            accountID: accountID,
            metadata: metadataReader.metadata(in: directory.files)
        )
        var result = CollectedEntries()
        for file in directory.files where file.pathExtension == "dat" {
            guard let entry = datReader.entry(from: file, context: context) else { continue }
            result.entries.append(entry)

            let transitions = transitionReader.transitions(at: directory.url.appendingPathComponent("\(entry.pid).models"))
            if transitions.count > 1 {
                result.histories[entry.key] = transitions
            }
            let subagents = subagentReader.stats(at: directory.url.appendingPathComponent("\(entry.pid).subagents.json"))
            if !subagents.isEmpty {
                result.subagents[entry.key] = subagents
            }
        }
        return result
    }
}
