import Foundation

/**
 solid-name: SubagentActivity
 solid-category: model
 solid-description: What exists on disk for the subagents of an agent, its subagent folders, its project folder and the latest change time
   across them.
 */
struct SubagentActivity {
    let directories: [(dir: URL, worktreeName: String?)]
    let projectDir: URL
    let latestModification: Date

    var hasContent: Bool {
        !directories.isEmpty || latestModification > .distantPast
    }
}
