import Foundation

/**
 solid-name: JSONLWorkingDirReading
 solid-category: abstraction
 solid-description: Contract for reading the working directory recorded in the first line of a transcript.
 */
protocol JSONLWorkingDirReading {
    func workingDir(of file: URL) -> String?
}

/**
 solid-name: FirstLineWorkingDirReader
 solid-category: service
 solid-description: Reads the cwd field of the first JSON line of a transcript file.
 */
struct FirstLineWorkingDirReader: JSONLWorkingDirReading {
    func workingDir(of file: URL) -> String? {
        guard let data = try? Data(contentsOf: file),
              let content = String(data: data, encoding: .utf8),
              let firstLine = content.split(separator: "\n").first,
              let lineData = firstLine.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: lineData) as? [String: Any]
        else { return nil }

        return json["cwd"] as? String
    }
}
