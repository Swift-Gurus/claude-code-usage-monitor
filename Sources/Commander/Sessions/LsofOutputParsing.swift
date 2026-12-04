import Foundation

/**
 solid-name: LsofOutputParsing
 solid-category: abstraction
 solid-description: Contract for parsing lsof field output into process and name records.
 */
protocol LsofOutputParsing {
    func records(from output: String) -> [LsofRecord]
}

/**
 solid-name: LsofOutputParser
 solid-category: utility
 solid-description: Parses `lsof -Fn` output where p lines announce a process ID and following n lines list its names.
 */
struct LsofOutputParser: LsofOutputParsing {
    func records(from output: String) -> [LsofRecord] {
        var records: [LsofRecord] = []
        var currentPID: Int?
        for line in output.split(separator: "\n") {
            if line.hasPrefix("p") {
                currentPID = Int(line.dropFirst())
            } else if line.hasPrefix("n"), let pid = currentPID {
                records.append(LsofRecord(pid: pid, name: String(line.dropFirst())))
            }
        }
        return records
    }
}
