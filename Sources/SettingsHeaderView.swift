import SwiftUI

/**
 solid-name: SettingsHeaderView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the settings screen back button and title with fonts sized for the display mode.
 */
struct SettingsHeaderView: View {
    let settings: AppSettings
    let onDismiss: () -> Void

    var body: some View {
        // 1 layout for button
        HStack {
            Button {
                onDismiss()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .font(settings.displayMode == .window ? .body : .caption)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.blue)

            Spacer()

            Text("Settings")
                .font(settings.displayMode == .window ? .title3 : .headline)
        }
    }
}
