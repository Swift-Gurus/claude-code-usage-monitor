import SwiftUI

/**
 solid-name: LogViewerDefaultsSection
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the toggles that choose whether thinking and tool details start expanded in the log viewer.
 */
struct LogViewerDefaultsSection: View {
    @Bindable var settings: AppSettings

    var body: some View {
        // Log viewer expand defaults
        // 24. layot for log viewwe defaults
        SettingsSection(title: "Log Viewer Defaults") {
            Toggle("Always expand thinking", isOn: $settings.expandThinking)
                .font(.caption)
            Toggle("Always expand tools", isOn: $settings.expandTools)
                .font(.caption)
        }
    }
}
