import Foundation

/**
 solid-name: AgentCandidate
 solid-category: model
 solid-description: A decoded agent file together with the source folder it came from and the account that owns it.
 */
struct AgentCandidate {
    let json: AgentFileData
    let source: AgentSource
    let account: Account
}
