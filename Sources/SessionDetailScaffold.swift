import SwiftUI

/**
 solid-name: SessionDetailScaffold
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Shared presentation shell for inspect-session screens. Owns the window-vs-popover layout around the header so Claude and Codex
    detail screens only provide their content.
 */
struct SessionDetailScaffold<Content: View>: View {
    let title: String
    let settings: AppSettings
    let openFileHelp: String
    let onDismiss: () -> Void
    let onOpenFile: (() -> Void)?
    @ViewBuilder let content: () -> Content

    var body: some View {
        if settings.displayMode == .window {
            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.horizontal, 16)
                ScrollView {
                    content()
                        .padding(16)
                }
                .scrollIndicators(.visible)
            }
        } else {
            VStack(alignment: .leading, spacing: 12) {
                header
                content()
            }
            .padding(16)
        }
    }

    private var header: some View {
        SessionDetailHeader(
            title: title,
            settings: settings,
            openFileHelp: openFileHelp,
            onDismiss: onDismiss,
            onOpenFile: onOpenFile
        )
    }
}
