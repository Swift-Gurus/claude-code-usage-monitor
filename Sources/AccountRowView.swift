import SwiftUI

/**
 solid-name: AccountRowView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows one account card with its header, alias, directory and plan controls.
 */
struct AccountRowView: View {
    @Bindable var settings: AppSettings
    let account: Account
    @Binding var editingAccountID: UUID?
    @Binding var editingName: String

    var body: some View {
        // 25. laoyt for account row
        VStack(alignment: .leading, spacing: 4) {
            AccountRowHeaderView(
                settings: settings,
                account: account,
                editingAccountID: $editingAccountID,
                editingName: $editingName
            )
            // Alias field
            // 26. deciding when to show agent row?
            if let idx = settings.accounts.firstIndex(where: { $0.id == account.id }) {
                AccountAliasRow(alias: $settings.accounts[idx].alias, displayName: account.displayName)
            }
            Text(account.claudeDir)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
            AccountRowControlsView(settings: settings, account: account)
        }
        .padding(6)
        .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 6))
    }
}
