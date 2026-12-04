import SwiftUI

/// Popover navigation branch: the settings screen.
struct SettingsScreenView: View {
    let settings: AppSettings
    let directories: AccountDirectoryTools
    let onDismiss: () -> Void

    var body: some View {
        PopoverScreenScroll(displayMode: settings.displayMode) {
            SettingsView(settings: settings, directories: directories, onDismiss: onDismiss)
        }
    }
}

#Preview {
    SettingsScreenView(settings: AppSettings(), directories: AccountDirectoryToolsFactory().makeTools()) {}
}
