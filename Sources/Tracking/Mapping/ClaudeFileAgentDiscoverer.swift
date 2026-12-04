import Foundation

/**
 solid-name: ClaudeFileAgentDiscoverer
 solid-category: service
 solid-description: Discovers CLI and Commander agents by collecting live candidates, keeping verified Claude processes, mapping them to
   agents and persisting their project association.
 */
struct ClaudeFileAgentDiscoverer: FileAgentDiscovering {
    private let candidates: AgentCandidateCollecting
    private let filter: AgentCandidateFiltering
    private let mapper: AgentFileAgentMapping
    private let projects: ProjectFileWriting

    init(
        candidates: AgentCandidateCollecting,
        filter: AgentCandidateFiltering,
        mapper: AgentFileAgentMapping,
        projects: ProjectFileWriting
    ) {
        self.candidates = candidates
        self.filter = filter
        self.mapper = mapper
        self.projects = projects
    }

    func discoverAgents(accounts: [Account], day: String) -> [AgentInfo] {
        filter.filter(candidates.candidates(accounts: accounts, day: day)).map { candidate in
            let agent = mapper.makeAgent(from: candidate)
            projects.writeProject(agent.workingDir, for: candidate, day: day)
            return agent
        }
    }
}
