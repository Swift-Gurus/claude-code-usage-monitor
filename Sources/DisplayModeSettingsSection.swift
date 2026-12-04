import SwiftUI

/**
 solid-name: DisplayModeSettingsSection
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the display mode picker and the button that applies the change by restarting the app.
 */
struct DisplayModeSettingsSection: View {
    @Bindable var settings: AppSettings

    var body: some View {
        // 2 layout for Display mode
        SettingsSection(title: "Display Mode") {
            SegmentedOptionPicker(selection: $settings.displayMode, options: DisplayMode.allCases, label: \.label)
            Button {
                AppSettings.relaunch()
            } label: {
                Text("Apply & Restart")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            .disabled(!settings.displayModeChanged)
        }
    }
}
