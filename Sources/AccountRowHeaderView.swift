import SwiftUI

/**
 solid-name: AccountRowHeaderView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows an account's editable name, plan badge and remove button.
 */
struct AccountRowHeaderView: View {
    @Bindable var settings: AppSettings
    let account: Account
    @Binding var editingAccountID: UUID?
    @Binding var editingName: String

    var body: some View {
        // 29.account header
        HStack(spacing: 6) {
            // 30. desicion when to show Textfield
            if editingAccountID == account.id {
                TextField("Name", text: $editingName) {
                    // 31 decision logic as well? or filtering selection?
                    if let idx = settings.accounts.firstIndex(where: { $0.id == account.id }) {
                        settings.accounts[idx].name = editingName
                    }
                    editingAccountID = nil
                }
                .textFieldStyle(.roundedBorder)
                .font(.caption)
                .frame(width: 80)
            } else {
                Text(account.name)
                    .font(.caption)
                    .fontWeight(.medium)
                    .onTapGesture {
                        editingAccountID = account.id
                        editingName = account.name
                    }
                    .accessibilityAddTraits(.isButton)
            }
            AccountPlanBadge(accountType: account.accountType)
            Spacer()
            // 31. another decision logic and custom
            if settings.accounts.count > 1 {
                Button {
                    // 32. how to remove
                    settings.accounts.removeAll { $0.id == account.id }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .foregroundStyle(.red)
                        .font(.caption)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
