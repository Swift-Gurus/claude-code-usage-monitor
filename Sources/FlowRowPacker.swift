import SwiftUI

/**
 solid-name: FlowRowPacker
 solid-category: utility
 solid-stack: [swiftui]
 solid-description: Packs layout subviews into wrapping rows that fit the proposed width and never exceed the maximum line count.
 */
struct FlowRowPacker {
    let spacing: CGFloat
    let maxLines: Int

    func rows(proposal: ProposedViewSize, subviews: LayoutSubviews) -> [[LayoutSubview]] {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[LayoutSubview]] = [[]]
        var rowWidth: CGFloat = 0

        for subview in subviews {
            guard rows.count <= maxLines else { break }
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth, !rows[rows.count - 1].isEmpty {
                if rows.count >= maxLines {
                    break
                }
                rows.append([])
                rowWidth = 0
            }
            rows[rows.count - 1].append(subview)
            rowWidth += size.width + spacing
        }
        return rows
    }
}
