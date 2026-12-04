import SwiftUI

/**
 solid-name: VisibleLimitsSettingsSection
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the pickers for how many agents, subagents and log messages show before scrolling.
 */
struct VisibleLimitsSettingsSection: View {
    @Bindable var settings: AppSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Max visible agents
            // 21. layout for max  visible agents
            SegmentedSettingSection(
                title: "Visible Agents Before Scroll",
                selection: $settings.maxVisibleAgents,
                options: [2, 3, 5, 8, 10]
            ) { "\($0)" }

            Divider()

            // Max visible subagents
            // 22. layout for max visible subagents
            SegmentedSettingSection(
                title: "Visible Subagents Before Scroll",
                selection: $settings.maxVisibleSubagents,
                options: [3, 5, 8, 10, 15]
            ) { "\($0)" }

            Divider()

            // Max visible log messages
            // 23. laoyt for max visible log messages
            SegmentedSettingSection(
                title: "Visible Log Messages Before Scroll",
                selection: $settings.maxVisibleLogMessages,
                options: [5, 8, 12, 20, 50]
            ) { "\($0)" }
        }
    }
}
