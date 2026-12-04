import Foundation

/**
 solid-name: CodexAccountIdentity
 solid-category: model
 solid-description: Identity of the synthetic Codex account, matching the identifier the agent tracker assigns to Codex agents.
 */
struct CodexAccountIdentity {
    /// 5A4C2F3A-6F5E-4F53-9D6B-1A8D7A2F4E11
    let accountID = UUID(uuid: (
        0x5A, 0x4C, 0x2F, 0x3A, 0x6F, 0x5E, 0x4F, 0x53,
        0x9D, 0x6B, 0x1A, 0x8D, 0x7A, 0x2F, 0x4E, 0x11
    ))
    let accountName = "Codex"
}
