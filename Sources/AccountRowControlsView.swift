import SwiftUI

/**
 solid-name: AccountRowControlsView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the plan picker of an account and the rate limit hint for consumer plans.
 */
struct AccountRowControlsView: View {
    @Bindable var settings: AppSettings
    let account: Account

    var body: some View {
        // 32. account control layout
        // 33. when to show
        if let idx = settings.accounts.firstIndex(where: { $0.id == account.id }) {
            Picker("Plan", selection: $settings.accounts[idx].accountType) {
                ForEach(AccountType.allCases, id: \.self) { type in
                    Text(type.label).tag(type)
                }
            }
            .labelsHidden()
            .font(.caption)

            // 34 when to show rate limmits
            if account.accountType.hasRateLimits {
                Text("Rolling window rate limits · shared with Claude web")
                    .font(.system(size: 9))
                    .foregroundStyle(.tertiary)
            }
        }
    }
}
