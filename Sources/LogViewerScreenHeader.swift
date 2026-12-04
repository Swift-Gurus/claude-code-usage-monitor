import SwiftUI

/**
 solid-name: LogViewerScreenHeader
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays the log viewer header with its title, panel toggles and the stop, dismiss and open file actions.
 */
struct LogViewerScreenHeader<VM: LogViewerState>: View {
    let vm: VM
    let session: LogViewerSessionContext
    let settings: AppSettings
    let urlOpener: URLOpening
    let onDismiss: () -> Void
    @Binding var ui: LogViewerUIState

    private var style: LogViewerDisplayStyle {
        LogViewerDisplayStyle(settings: settings)
    }

    var body: some View {
        LogViewerHeaderSubview(
            title: session.title,
            isConnected: session.canSendInput,
            showTaskPanel: $ui.showTaskPanel,
            hasTasks: !vm.taskList.isEmpty,
            showStatsPanel: $ui.showStatsPanel,
            hasStats: LogViewerSidePanel(state: vm, ui: ui).hasStats,
            canStop: session.canSendInput,
            navFont: style.navFont,
            titleFont: style.titleFont,
            onDismiss: onDismiss,
            onStop: session.stop
        ) { urlOpener.open(vm.fileURL) }
    }
}
