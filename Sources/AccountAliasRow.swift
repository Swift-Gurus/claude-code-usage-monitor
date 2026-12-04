import SwiftUI

/**
 solid-name: AccountAliasRow
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the alias text field of an account and the resulting display name when an alias is set.
 */
struct AccountAliasRow: View {
    @Binding var alias: String
    let displayName: String

    var body: some View {
        // 27. laoyt for row body
        HStack(spacing: 4) {
            Text("Alias:")
                .font(.caption2)
                .foregroundStyle(.tertiary)
            TextField("e.g. 🏢 Work", text: $alias)
                .textFieldStyle(.roundedBorder)
                .font(.caption2)
                .frame(maxWidth: 140)
            // 28. decision when to show display name
            if !alias.isEmpty {
                Text("→ \(displayName)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
