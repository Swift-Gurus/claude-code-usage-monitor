import SwiftUI

/// A DisclosureGroup wrapper that takes an initial expanded state from settings.
struct ExpandableSection<Content: View, Label: View>: View {
    @State private var isExpanded: Bool
    let tintColor: Color
    @ViewBuilder let content: () -> Content
    @ViewBuilder let label: () -> Label

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            content()
        } label: {
            label()
        }
        .tint(tintColor)
    }

    init(
        expanded: Bool,
        tintColor: Color,
        @ViewBuilder content: @escaping () -> Content,
        @ViewBuilder label: @escaping () -> Label
    ) {
        _isExpanded = State(initialValue: expanded)
        self.tintColor = tintColor
        self.content = content
        self.label = label
    }
}

#Preview {
    ExpandableSection(expanded: true, tintColor: .blue) {
        Text("Expanded content")
    } label: {
        Text("Section")
    }
    .padding()
}
