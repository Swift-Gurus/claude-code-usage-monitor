import Foundation

/**
 solid-name: AgentFileDecoding
 solid-category: abstraction
 solid-description: Contract for reading one agent file into its data, or nothing when it cannot be read.
 */
protocol AgentFileDecoding {
    func decode(at url: URL) -> AgentFileData?
}
