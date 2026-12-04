import SwiftUI

/// Icon + label content for the "Open Session Logs" button.
struct OpenSessionLogButtonContent: View {
    var body: some View {
        HStack(spacing: 6) {
            icon
            label
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var icon: some View {
        Image(systemName: "doc.text.magnifyingglass").foregroundStyle(.blue)
    }

    private var label: some View {
        Text("Open Session Logs…").font(.caption).fontWeight(.medium)
    }
}

#Preview {
    OpenSessionLogButtonContent()
}
