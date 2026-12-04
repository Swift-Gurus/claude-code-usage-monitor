import Foundation

/**
 solid-name: DesktopSession
 solid-category: model
 solid-description: A Claude desktop app session with the metadata of its session file. The cli session id maps to a transcript under the
   Claude projects folder.
 */
struct DesktopSession {
    let cliSessionID: String // maps to JSONL in .claude/projects/
    let cwd: String // working directory
    let originCwd: String // original project root (for worktrees)
    let model: String // e.g. "claude-opus-4-7[1m]"
    let title: String // session title
    let worktreeName: String // e.g. "friendly-bose"
    let branch: String // e.g. "claude/friendly-bose"
    let lastActivityAt: Date
}
