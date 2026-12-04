import Foundation

public extension AppSettings {
    var expandThinking: Bool {
        get { logViewer.expandThinking }
        set { logViewer.expandThinking = newValue }
    }

    var expandTools: Bool {
        get { logViewer.expandTools }
        set { logViewer.expandTools = newValue }
    }

    var accounts: [Account] {
        get { accountStore.accounts }
        set { accountStore.accounts = newValue }
    }

    /// Which account to show in status bar. nil = combined (all accounts).
    var statusBarAccountID: UUID? {
        get { accountStore.statusBarAccountID }
        set { accountStore.statusBarAccountID = newValue }
    }
}
