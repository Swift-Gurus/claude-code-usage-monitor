import Foundation

/**
 solid-name: ClaudeTranscriptServices
 solid-category: model
 solid-description: Holds the wired Claude transcript services used by callers, covering path encoding, project and subagent directory lookup,
   session, subagent, bare child and tool parsing.
 */
struct ClaudeTranscriptServices {
    let pathEncoder: SessionPathEncoding
    let projects: ClaudeProjectLocating
    let projectRoots: ProjectRootResolving
    let directories: DirectoryLocating
    let sessions: JSONLSessionParsing
    let subagentCosts: SessionSubagentCostParsing
    let directoryCosts: SubagentDirectoryCostParsing
    let bareChildren: BareChildLocating
    let subagentMeta: SubagentMetaParsing
    let subagentDetails: SubagentDetailParsing
    let parentTools: ParentToolCounting
}
