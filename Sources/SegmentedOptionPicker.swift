import SwiftUI

/**
 solid-name: SegmentedOptionPicker
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows a segmented picker with a hidden label that lists the given options in order.
 */
struct SegmentedOptionPicker<Option: Hashable>: View {
    @Binding var selection: Option
    let options: [Option]
    let label: (Option) -> String

    var body: some View {
        Picker("", selection: $selection) {
            ForEach(options, id: \.self) { option in
                Text(label(option)).tag(option)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
    }
}
