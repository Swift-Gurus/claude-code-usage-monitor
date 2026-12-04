import SwiftUI

/**
 solid-name: StatusBarAccountSection
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shows the picker that selects which account, or all combined, the status bar reports.
 */
struct StatusBarAccountSection: View {
    @Bindable var settings: AppSettings

    var body: some View {
        // 12 layout for list?
        SettingsSection(title: "Status Bar Account") {
            // 13. picker setup
            // 14. picker busines logic
            Picker("", selection: Binding(
                get: { settings.statusBarAccountID?.uuidString ?? "all" },
                set: { newVal in
                    settings.statusBarAccountID = newVal == "all" ? nil : UUID(uuidString: newVal)
                }
            )) {
                Text("All Combined").tag("all")
                ForEach(settings.accounts) { account in
                    Text(account.name).tag(account.id.uuidString)
                }
            }
            .labelsHidden()
        }
    }
}
