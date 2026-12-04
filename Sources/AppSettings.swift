import SwiftUI

/**
 solid-name: AppSettings
 solid-category: model
 solid-description: Aggregates the persisted display, agent list, log viewer and account settings behind one observable surface.
 */
@Observable
public final class AppSettings {
    let display: DisplaySettings
    let agentList: AgentListSettings
    let logViewer: LogViewerDefaults
    let accountStore: AccountSettings

    public var isLoading: Bool = false

    init(display: DisplaySettings, agentList: AgentListSettings, logViewer: LogViewerDefaults, accountStore: AccountSettings) {
        self.display = display
        self.agentList = agentList
        self.logViewer = logViewer
        self.accountStore = accountStore
    }

    public convenience init() {
        let store = UserDefaultsSettingsStore(defaults: .standard)
        self.init(
            display: DisplaySettings(reader: store, writer: store),
            agentList: AgentListSettings(reader: store, writer: store),
            logViewer: LogViewerDefaults(reader: store, writer: store),
            accountStore: AccountSettings(reader: store, writer: store)
        )
    }

    public static func relaunch() {
        let url = Bundle.main.bundleURL
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        task.arguments = ["-n", url.path]
        try? task.run()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            NSApp.terminate(nil)
        }
    }
}
