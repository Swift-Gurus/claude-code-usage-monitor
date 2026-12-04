import Foundation

/**
 solid-name: DatFileReader
 solid-category: crud
 solid-description: Parses a usage .dat file holding cost, lines added, lines removed and model into a DatEntry for a given context.
 */
struct DatFileReader {
    func entry(from file: URL, context: DatEntryContext) -> DatEntry? {
        guard let content = try? String(contentsOf: file, encoding: .utf8) else {
            return nil
        }
        let parts = content.trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: " ")

        let pid = file.deletingPathExtension().lastPathComponent
        let cost = Double(parts.first ?? "0") ?? 0
        let la = parts.count > 1 ? (Int(parts[1]) ?? 0) : 0
        let lr = parts.count > 2 ? (Int(parts[2]) ?? 0) : 0
        let model = parts.count > 3 ? parts[3...].joined(separator: " ") : ""

        return DatEntry(
            pid: pid,
            day: context.day,
            cost: cost,
            absoluteCost: cost,
            linesAdded: la,
            linesRemoved: lr,
            model: model,
            source: context.source,
            project: context.metadata.projects[pid] ?? "",
            sessionID: context.metadata.sessions[pid] ?? "",
            accountID: context.accountID
        )
    }
}
