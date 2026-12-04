import SwiftUI

/**
 solid-name: AddCustomAccountButton
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the button that lets the user choose a custom .claude directory and reports the chosen location.
 */
struct AddCustomAccountButton: View {
    let picker: ClaudeDirectoryPicking
    let onPick: (URL) -> Void

    var body: some View {
        Button {
            if let url = picker.pickClaudeDirectory() {
                onPick(url)
            }
        } label: {
            // 10, layout for custom button
            HStack(spacing: 4) {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(.blue)
                Text("Add Custom...")
                    .font(.caption)
            }
        }
        .buttonStyle(.plain)
        .padding(.top, 2)
    }
}
