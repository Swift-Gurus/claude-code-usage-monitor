import Foundation

/**
 solid-name: JSONLTranscriptScanner
 solid-category: service
 solid-description: Reads a JSONL transcript, decodes every line into a JSONLEntry and forwards it to the observers. Unreadable files and
   undecodable lines are skipped.
 */
struct JSONLTranscriptScanner: TranscriptScanning {
    private let decoder: JSONDecoder

    init(decoder: JSONDecoder) {
        self.decoder = decoder
    }

    func scan(at url: URL, observers: [JSONLEntryObserving]) {
        guard let data = try? Data(contentsOf: url), let content = String(data: data, encoding: .utf8) else {
            return
        }
        for line in content.split(separator: "\n") {
            guard let lineData = line.data(using: .utf8),
                  let entry = try? decoder.decode(JSONLEntry.self, from: lineData)
            else { continue }

            for observer in observers {
                observer.observe(entry)
            }
        }
    }
}
