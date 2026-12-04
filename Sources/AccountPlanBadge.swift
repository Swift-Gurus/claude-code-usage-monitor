import SwiftUI

/**
 solid-name: AccountPlanBadge
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows a small tinted badge with the plan label of an account type.
 */
struct AccountPlanBadge: View {
    let accountType: AccountType

    var body: some View {
        let badgeColor: Color = accountType == .enterprise ? .blue : .orange
        Text(accountType.label)
            .font(.system(size: 9))
            .foregroundStyle(badgeColor)
            .padding(.horizontal, 4)
            .padding(.vertical, 1)
            .background(badgeColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 3))
    }
}
