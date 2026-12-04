import SwiftUI

/**
 solid-name: QuestionHeaderView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays the short header of a question prompt and hides itself when the header is empty.
 */
struct QuestionHeaderView: View {
    let header: String

    var body: some View {
        if !header.isEmpty {
            Text(header)
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
        }
    }
}
