import SwiftUI

/**
 solid-name: LogViewerSections
 solid-category: utility
 solid-stack: [swiftui]
 solid-description: Builds the header, side panel, message list and input footer of the log viewer from its state, session and settings.
 */
struct LogViewerSections<VM: LogViewerState & LogViewerActions> {
    let vm: VM
    let session: LogViewerSessionContext
    let settings: AppSettings
    let urlOpener: URLOpening
    let onDismiss: () -> Void
    let ui: Binding<LogViewerUIState>

    private var style: LogViewerDisplayStyle {
        LogViewerDisplayStyle(settings: settings)
    }

    var sidePanel: LogViewerSidePanel {
        LogViewerSidePanel(state: vm, ui: ui.wrappedValue)
    }

    var header: some View {
        LogViewerScreenHeader(
            vm: vm,
            session: session,
            settings: settings,
            urlOpener: urlOpener,
            onDismiss: onDismiss,
            ui: ui
        )
    }

    var messageScroll: some View {
        LogViewerMessageScrollSubview(
            isLoading: vm.isLoading,
            messages: vm.messages,
            displayedMessages: vm.displayedMessages,
            roleLabel: vm.roleLabel,
            expandThinking: settings.expandThinking,
            expandTools: settings.expandTools,
            toolResultLookup: vm.toolResultLookup,
            scrollHeight: style.scrollHeight
        )
    }

    var inputFooter: some View {
        LogViewerInputFooterSubview(
            inputText: ui.inputText,
            canSendInput: session.canSendInput,
            pendingPrompt: vm.pendingPrompt,
            onSend: sendInput
        )
    }

    func startLifecycle() async {
        await vm.startViewLifecycle(bridge: session.bridge)
    }

    private func sendInput() {
        vm.send(ui.wrappedValue.inputText, via: session.bridge)
        ui.wrappedValue.inputText = ""
    }
}
