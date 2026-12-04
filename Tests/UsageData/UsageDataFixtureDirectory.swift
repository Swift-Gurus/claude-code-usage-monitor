import ClaudeUsageBarLib
import Foundation

/**
 solid-name: UsageDataFixtureDirectory
 solid-category: test-fixture
 solid-description: Writes date-organized usage files (.dat, .models, .project, .agent.json, .subagents.json) under a temporary root.
 */
struct UsageDataFixtureDirectory {
    let root: URL
    private let calendar = Calendar.current

    var today: Date {
        calendar.startOfDay(for: Date())
    }

    var firstOfMonth: Date {
        calendar.date(from: calendar.dateComponents([.year, .month], from: today)) ?? today
    }

    var lastOfPreviousMonth: Date {
        calendar.date(byAdding: .day, value: -1, to: firstOfMonth) ?? firstOfMonth
    }

    func daysAgo(_ days: Int) -> Date {
        calendar.date(byAdding: .day, value: -days, to: today) ?? today
    }

    func write(_ record: DatRecord, on day: Date) throws {
        try record.fileContent.write(to: file("\(record.pid).dat", on: day), atomically: true, encoding: .utf8)
    }

    func writeCommander(_ record: DatRecord, on day: Date) throws {
        let commanderRoot = root.appendingPathComponent("commander")
        try record.fileContent.write(to: file("\(record.pid).dat", on: day, under: commanderRoot), atomically: true, encoding: .utf8)
    }

    func writeModels(pid: String, on day: Date, lines: [ModelSwitchLine]) throws {
        let content = lines.map(\.fileLine).joined(separator: "\n")
        try content.write(to: file("\(pid).models", on: day), atomically: true, encoding: .utf8)
    }

    func writeProject(_ path: String, pid: String, on day: Date) throws {
        try path.write(to: file("\(pid).project", on: day), atomically: true, encoding: .utf8)
    }

    func writeSession(_ sessionID: String, pid: String, on day: Date) throws {
        let content = try JSONSerialization.data(withJSONObject: ["session_id": sessionID])
        try content.write(to: file("\(pid).agent.json", on: day))
    }

    func writeSubagents(_ stats: [String: SourceModelStats], pid: String, on day: Date) throws {
        try JSONEncoder().encode(stats).write(to: file("\(pid).subagents.json", on: day))
    }

    private func file(_ name: String, on day: Date) throws -> URL {
        try file(name, on: day, under: root)
    }

    private func file(_ name: String, on day: Date, under base: URL) throws -> URL {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let directory = base.appendingPathComponent(formatter.string(from: day))
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appendingPathComponent(name)
    }
}
