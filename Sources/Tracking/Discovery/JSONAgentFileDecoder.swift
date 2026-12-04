import Foundation

/**
 solid-name: JSONAgentFileDecoder
 solid-category: service
 solid-description: Reads an agent file from disk and decodes its JSON content.
 */
struct JSONAgentFileDecoder: AgentFileDecoding {
    private let decoder: JSONDecoder

    init(decoder: JSONDecoder) {
        self.decoder = decoder
    }

    func decode(at url: URL) -> AgentFileData? {
        // 8. reading from a file, if moved to SQL, will need to change
        guard let data = try? Data(contentsOf: url) else {
            return nil
        }
        return try? decoder.decode(AgentFileData.self, from: data)
    }
}
