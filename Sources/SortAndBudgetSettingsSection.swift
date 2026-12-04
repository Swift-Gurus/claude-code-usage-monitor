import SwiftUI

/**
 solid-name: SortAndBudgetSettingsSection
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the pickers for the agent sort order, the subagent sort order and the subagent context budget.
 */
struct SortAndBudgetSettingsSection: View {
    @Bindable var settings: AppSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Agent Sort Order
            // 17 layout for sort order
            SegmentedSettingSection(
                title: "Agent Sort Order",
                selection: $settings.agentSortOrder,
                options: AgentSortOrder.allCases,
                label: \.label
            )

            Divider()

            // Subagent Sort Order
            // 18 layout for subagest sort order
            SegmentedSettingSection(
                title: "Subagent Sort Order",
                selection: $settings.subagentSortOrder,
                options: SubagentSortOrder.allCases,
                label: \.label
            )

            Divider()

            // Subagent Context Budget
            // 19. layoug for context budge
            SegmentedSettingSection(
                title: "Subagent Context Budget",
                hint: "Used to calculate context % in subagent drill-down",
                selection: $settings.subagentContextBudget,
                options: SubagentContextBudget.allCases,
                label: \.label
            )
        }
    }
}
