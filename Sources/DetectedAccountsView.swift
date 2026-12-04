import SwiftUI

/**
 solid-name: DetectedAccountsView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Lists detected .claude directories that are not accounts yet with a button to add each one.
 */
struct DetectedAccountsView: View {
    let paths: [String]
    let onAdd: (String) -> Void

    var body: some View {
        if !paths.isEmpty {
            Text("Detected")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.top, 4)
            ForEach(paths, id: \.self) { path in
                HStack(spacing: 6) {
                    Text(path)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Spacer()
                    Button("Add") { onAdd(path) }
                        .font(.caption2)
                }
            }
        }
    }
}
