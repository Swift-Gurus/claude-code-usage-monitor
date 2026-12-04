import SwiftUI

/**
 solid-name: SessionDetailView
 solid-category: screen
 solid-stack: [swiftui]
 solid-description: Generic inspect-session screen built from shared sections. Claude and Codex wrappers provide source-specific section content while
    reusing a single detail view surface.
 */
struct SessionDetailView<SummarySection: View, ChildSection: View, LogSection: View>: View {
    let title: String
    let settings: AppSettings
    let openFileHelp: String
    let onDismiss: () -> Void
    let onOpenFile: (() -> Void)?
    @ViewBuilder let summarySection: () -> SummarySection
    @ViewBuilder let childSection: () -> ChildSection
    @ViewBuilder let logSection: () -> LogSection

    var body: some View {
        SessionDetailScaffold(
            title: title,
            settings: settings,
            openFileHelp: openFileHelp,
            onDismiss: onDismiss,
            onOpenFile: onOpenFile
        ) {
            VStack(alignment: .leading, spacing: 12) {
                summarySection()
                childSection()
                Divider()
                logSection()
            }
        }
    }
}
