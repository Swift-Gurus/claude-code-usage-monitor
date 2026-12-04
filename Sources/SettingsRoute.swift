import SwiftUI

/// Popover router branch for the settings screen.
struct SettingsRoute: View {
    let settings: AppSettings
    let navigation: PopoverNavigationState
    let directories: AccountDirectoryTools

    var body: some View {
        SettingsScreenView(settings: settings, directories: directories, onDismiss: navigation.closeSettings)
    }
}

#Preview {
    SettingsRoute(
        settings: AppSettings(),
        navigation: PopoverNavigationState(),
        directories: AccountDirectoryToolsFactory().makeTools()
    )
}
