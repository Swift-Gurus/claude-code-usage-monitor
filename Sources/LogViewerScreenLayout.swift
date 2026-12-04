import SwiftUI

/**
 solid-name: LogViewerScreenLayout
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Arranges the log viewer sections with a sticky header or inline in the content container.
 */
struct LogViewerScreenLayout<VM: LogViewerState & LogViewerActions>: View {
    let sections: LogViewerSections<VM>
    let stickyHeader: Bool

    var body: some View {
        if stickyHeader {
            StickyHeaderLayout(
                showTaskPanel: sections.sidePanel.isVisible,
                header: { sections.header },
                logContent: { logContent },
                taskPanel: { sections.sidePanel }
            )
        } else {
            logContent
        }
    }

    private var logContent: some View {
        LogViewerContentLayout(
            showHeader: !stickyHeader,
            header: { sections.header },
            showSidePanel: !stickyHeader && sections.sidePanel.isVisible,
            sidePanel: { sections.sidePanel },
            messageScroll: { sections.messageScroll },
            inputFooter: { sections.inputFooter },
            pendingPrompt: sections.vm.pendingPrompt,
            bridge: sections.session.bridge,
            canSendInput: sections.session.canSendInput,
            onAppearLifecycle: sections.startLifecycle
        )
    }
}
