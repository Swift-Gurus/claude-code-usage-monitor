import Foundation

/**
 solid-name: JSONLFallbackWriter
 solid-category: service
 solid-description: JSONL based fallback for accounts without statusline integration. Parses recently changed transcripts and writes their
   session files under a synthetic PID.
 */
struct JSONLFallbackWriter {
    private let transcripts: ChangedTranscriptFinding
    private let jsonlParser: JSONLSessionParsing
    private let fileWriter: SessionFileWriting
    private let workingDirs: JSONLWorkingDirReading

    init(
        transcripts: ChangedTranscriptFinding,
        jsonlParser: JSONLSessionParsing,
        fileWriter: SessionFileWriting,
        workingDirs: JSONLWorkingDirReading
    ) {
        self.transcripts = transcripts
        self.jsonlParser = jsonlParser
        self.fileWriter = fileWriter
        self.workingDirs = workingDirs
    }

    func writeJSONLBasedData(account: Account, todayStr: String) {
        let todayDir = account.usageDir.appendingPathComponent(todayStr)
        for file in transcripts.changedTranscripts(in: account.projectsDir) {
            writeSession(from: file, todayDir: todayDir)
        }
    }

    private func writeSession(from file: URL, todayDir: URL) {
        let sessionID = file.deletingPathExtension().lastPathComponent
        guard let workingDir = workingDirs.workingDir(of: file),
              let usage = jsonlParser.parseSession(at: file, sessionID: sessionID, workingDir: workingDir)
        else { return }

        let syntheticPID = abs(sessionID.hashValue % 1_000_000) + 900_000
        fileWriter.writeSessionFiles(pid: syntheticPID, usage: usage, todayDir: todayDir)
    }
}
