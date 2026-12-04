import SwiftUI

struct SettingsView: View {
    @Bindable var settings: AppSettings
    var onDismiss: () -> Void
    let directories: AccountDirectoryTools
    @State private var editingAccountID: UUID?
    @State private var editingName: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SettingsHeaderView(settings: settings, onDismiss: onDismiss)

            Divider()

            DisplayModeSettingsSection(settings: settings)

            Divider()

            // 3 Appearance
            SegmentedSettingSection(
                title: "Appearance",
                selection: $settings.appearanceMode,
                options: AppearanceMode.allCases,
                label: \.label
            )

            Divider()

            // Accounts
            AccountsSettingsSection(
                settings: settings,
                editingAccountID: $editingAccountID,
                editingName: $editingName,
                directories: directories
            )

            Divider()

            // Status Bar Account (only shown with multiple accounts)
            // 11 status bar layout
            if settings.accounts.count > 1 {
                StatusBarAccountSection(settings: settings)

                Divider()
            }

            // Status Bar Period
            // 15. layout for status bar perioud
            SegmentedSettingSection(
                title: "Status Bar Cost",
                selection: $settings.statusBarPeriod,
                options: StatusBarPeriod.allCases,
                label: \.label
            )

            Divider()

            // Agent and subagent sort orders and the subagent context budget
            SortAndBudgetSettingsSection(settings: settings)

            // 20. deciding when to show popover, if a different codition applied the logic changes
            if settings.displayMode == .popover {
                Divider()

                VisibleLimitsSettingsSection(settings: settings)
            }

            Divider()

            LogViewerDefaultsSection(settings: settings)
        }
    }

    init(settings: AppSettings, directories: AccountDirectoryTools, onDismiss: @escaping () -> Void) {
        self.settings = settings
        self.directories = directories
        self.onDismiss = onDismiss
    }
}
