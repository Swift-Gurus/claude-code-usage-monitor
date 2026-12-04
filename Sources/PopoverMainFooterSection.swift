import SwiftUI

/// "Open Project" and "Open Session Logs" buttons, per-account statusline status rows, and the Quit button.
struct PopoverMainFooterSection: View {
    let accounts: [Account]
    let onOpenProject: () -> Void
    let onOpenSessionLog: () -> Void
    let onInstallStatusline: (Account) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            PopoverOpenProjectButton(action: onOpenProject)
            PopoverOpenSessionLogButton(action: onOpenSessionLog)
            Divider()
            PopoverStatuslineStatusRows(accounts: accounts, onInstall: onInstallStatusline)
            PopoverQuitButton()
        }
    }
}

#Preview {
    PopoverMainFooterSection(
        accounts: [.default],
        onOpenProject: {},
        onOpenSessionLog: {},
        onInstallStatusline: { _ in }
    )
}
