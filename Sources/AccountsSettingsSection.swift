import SwiftUI

/**
 solid-name: AccountsSettingsSection
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the account rows, the detected directories to add and the custom directory button.
 */
struct AccountsSettingsSection: View {
    @Bindable var settings: AppSettings
    @Binding var editingAccountID: UUID?
    @Binding var editingName: String
    let directories: AccountDirectoryTools

    /// Detected accounts suggestion
    /// 5 deciding what suggested
    private var suggestions: [String] {
        let existing = Set(settings.accounts.map(\.claudeDir))
        return directories.detector.detectClaudeDirs().filter { !existing.contains($0) }
    }

    var body: some View {
        // 4 layout for accounts
        SettingsSection(title: "Accounts") {
            Text("Add .claude directories from different accounts")
                .font(.caption2)
                .foregroundStyle(.secondary)

            ForEach(settings.accounts) { account in
                AccountRowView(
                    settings: settings,
                    account: account,
                    editingAccountID: $editingAccountID,
                    editingName: $editingName
                )
            }

            DetectedAccountsView(paths: suggestions) { path in
                settings.accounts.append(Account(claudeDirectory: URL(fileURLWithPath: path)))
            }

            AddCustomAccountButton(picker: directories.picker) { url in
                settings.accounts.append(Account(claudeDirectory: url))
            }
        }
    }
}
