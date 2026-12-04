import SwiftUI

/**
 solid-name: SegmentedSettingSection
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows a titled settings section with an optional hint and a segmented picker to choose one option.
 */
struct SegmentedSettingSection<Option: Hashable>: View {
    let title: String
    var hint: String = ""
    @Binding var selection: Option
    let options: [Option]
    let label: (Option) -> String

    var body: some View {
        SettingsSection(title: title) {
            if !hint.isEmpty {
                Text(hint)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            SegmentedOptionPicker(selection: $selection, options: options, label: label)
        }
    }
}
