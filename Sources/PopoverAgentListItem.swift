import Foundation

/// One row in the popover's flattened agent list: a divider, an account header, or an agent.
public enum PopoverAgentListItem: Identifiable {
    case agent(AgentInfo)
    case divider(String)
    case header(PopoverAccountGroup)

    public var id: String {
        switch self {
        case let .divider(key):
            "div-\(key)"

        case let .header(group):
            "header-\(group.accountID.uuidString)"

        case let .agent(agent):
            "agent-\(agent.pid)"
        }
    }
}

/// Flattens grouped accounts into dividers + headers + agents, for indexed row-height measurement.
struct PopoverAgentListFlattener {
    let groups: [PopoverAccountGroup]

    var items: [PopoverAgentListItem] {
        var flattened: [PopoverAgentListItem] = []
        for (index, group) in groups.enumerated() {
            if index > 0 {
                flattened.append(.divider(group.accountID.uuidString))
            }
            flattened.append(.header(group))
            for agent in group.active {
                flattened.append(.agent(agent))
            }
            for agent in group.idle {
                flattened.append(.agent(agent))
            }
        }
        return flattened
    }
}
