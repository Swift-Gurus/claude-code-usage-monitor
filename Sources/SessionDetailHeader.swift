import SwiftUI

/**
 solid-name: SessionDetailHeader
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Renders the back button, centered title and optional open-file button of an inspect-session screen.
 */
struct SessionDetailHeader: View {
    let title: String
    let settings: AppSettings
    let openFileHelp: String
    let onDismiss: () -> Void
    let onOpenFile: (() -> Void)?

    private var navFont: Font {
        settings.displayMode == .window ? .body : .caption
    }

    private var titleFont: Font {
        settings.displayMode == .window ? .title3 : .headline
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Button { onDismiss() } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .font(navFont)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.blue)

                Spacer()

                Text(title)
                    .font(titleFont)
                    .lineLimit(1)

                Spacer()

                if let onOpenFile {
                    Button(action: onOpenFile) {
                        Image(systemName: "arrow.up.right.square")
                            .font(navFont)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.blue)
                    .help(openFileHelp)
                }
            }
            .padding(.vertical, 8)

            Divider()
        }
    }
}
