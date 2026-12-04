import SwiftUI

/**
 solid-name: SubagentRowsScrollView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays tappable subagent rows in a scroll view whose viewport height fits the visible rows in popover mode.
 */
struct SubagentRowsScrollView: View {
    let rows: [SubagentInfo]
    let settings: AppSettings
    let onSelect: (SubagentInfo) -> Void

    @State private var rowHeights: [Int: CGFloat] = [:]

    private let rowSpacing: CGFloat = 6

    private var viewportHeight: CGFloat? {
        if settings.displayMode == .window {
            return nil
        }
        let n = min(rows.count, settings.maxVisibleSubagents)
        guard rowHeights.count >= n else {
            return nil
        }
        let h = (0 ..< n).compactMap { rowHeights[$0] }.reduce(0, +)
        return h + rowSpacing * CGFloat(max(0, n - 1))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: rowSpacing) {
                ForEach(Array(rows.enumerated()), id: \.element.id) { idx, sub in
                    SubagentRowView(sub: sub, contextBudget: settings.subagentContextBudget)
                        .contentShape(Rectangle())
                        .onTapGesture { onSelect(sub) }
                        .accessibilityAddTraits(.isButton)
                        .background(GeometryReader { geo in
                            Color.clear.preference(
                                key: SubagentRowHeightsKey.self,
                                value: [idx: geo.size.height]
                            )
                        })
                }
            }
        }
        .scrollIndicators(.never)
        .frame(height: viewportHeight)
        .onPreferenceChange(SubagentRowHeightsKey.self) { heights in
            rowHeights = heights
        }
    }
}
