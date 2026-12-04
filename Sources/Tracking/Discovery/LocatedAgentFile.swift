import Foundation

/**
 solid-name: LocatedAgentFile
 solid-category: model
 solid-description: The location of an agent file together with the source folder it was found in.
 */
struct LocatedAgentFile {
    let url: URL
    let source: AgentSource
}
