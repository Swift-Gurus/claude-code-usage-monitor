import Foundation

/**
 solid-name: AgentListSettings
 solid-category: model
 solid-description: Holds the persisted agent and subagent list settings, which are sort orders, context budget and visible row limits.
 */
@Observable
final class AgentListSettings {
    var agentSortOrder: AgentSortOrder {
        didSet { writer.write(agentSortOrder.rawValue, for: .agentSortOrder) }
    }

    var subagentSortOrder: SubagentSortOrder {
        didSet { writer.write(subagentSortOrder.rawValue, for: .subagentSortOrder) }
    }

    var subagentContextBudget: SubagentContextBudget {
        didSet { writer.write(subagentContextBudget.rawValue, for: .subagentContextBudget) }
    }

    var maxVisibleAgents: Int {
        didSet { writer.write(maxVisibleAgents, for: .maxVisibleAgents) }
    }

    var maxVisibleSubagents: Int {
        didSet { writer.write(maxVisibleSubagents, for: .maxVisibleSubagents) }
    }

    var maxVisibleLogMessages: Int {
        didSet { writer.write(maxVisibleLogMessages, for: .maxVisibleLogMessages) }
    }

    private let writer: SettingsWriting

    init(reader: SettingsReading, writer: SettingsWriting) {
        self.writer = writer
        let sortRaw = reader.string(for: .agentSortOrder) ?? ""
        agentSortOrder = AgentSortOrder(rawValue: sortRaw) ?? .recentlyUpdated

        let budgetRaw = reader.string(for: .subagentContextBudget) ?? ""
        subagentContextBudget = SubagentContextBudget(rawValue: budgetRaw) ?? .m1

        let agentStored = reader.integer(for: .maxVisibleAgents)
        maxVisibleAgents = agentStored > 0 ? agentStored : 3

        let stored = reader.integer(for: .maxVisibleSubagents)
        maxVisibleSubagents = stored > 0 ? stored : 5

        let logStored = reader.integer(for: .maxVisibleLogMessages)
        maxVisibleLogMessages = logStored > 0 ? logStored : 8

        let subSortRaw = reader.string(for: .subagentSortOrder) ?? ""
        subagentSortOrder = SubagentSortOrder(rawValue: subSortRaw) ?? .cost
    }
}
