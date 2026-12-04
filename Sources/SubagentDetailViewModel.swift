import Foundation
import Observation

/**
 solid-name: SubagentDetailViewModel
 solid-category: viewmodel
 solid-stack: [structured-concurrency]
 solid-description: Manages subagent data loading, sorting, and polling for display.
 */
@Observable
final class SubagentDetailViewModel: SubagentDetailState, SubagentDetailActions {
    private(set) var snapshot = SubagentDetailsSnapshot()

    var subagents: [SubagentInfo] {
        snapshot.subagents
    }

    var parentTools: [String: Int] {
        snapshot.parentTools
    }

    private let agent: AgentInfo
    private let loader: SubagentDetailsLoading
    private let sorter: SubagentSorting

    init(agent: AgentInfo, loader: SubagentDetailsLoading, sorter: SubagentSorting) {
        self.agent = agent
        self.loader = loader
        self.sorter = sorter
    }

    func sortedSubagents(by order: SubagentSortOrder) -> [SubagentInfo] {
        sorter.sorted(subagents, by: order)
    }

    func logTarget(for subagent: SubagentInfo) -> LogTarget {
        if agent.source == .codex, let session = snapshot.codexSessions[subagent.agentID] {
            return .codexSession(session)
        }
        return .subagent(subagent)
    }

    func load() async {
        snapshot = await loader.load(current: snapshot)
    }

    func startPolling() async {
        await poll(interval: .seconds(2)) { [weak self] in
            await self?.load()
        }
    }
}
