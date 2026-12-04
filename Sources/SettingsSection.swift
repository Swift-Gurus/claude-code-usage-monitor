import SwiftUI

/**
 solid-name: SettingsSection
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Wraps settings content under a medium weight subheadline title.
 */
struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
            content()
        }
    }
}
