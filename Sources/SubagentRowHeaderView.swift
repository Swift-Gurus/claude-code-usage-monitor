import SwiftUI

/**
 solid-name: SubagentRowHeaderView
 solid-category: view-component
 solid-stack: [swiftui]
 solid-description: Displays a subagent's model, source and worktree tags, line changes and cost.
 */
struct SubagentRowHeaderView: View {
    let sub: SubagentInfo

    var body: some View {
        HStack {
            Text(sub.model).font(.caption).fontWeight(.medium).lineLimit(1)
            if !sub.sourceLabel.isEmpty {
                Text(sub.sourceLabel)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(.teal)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Color.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 3))
            }
            if !sub.worktreeName.isEmpty {
                Text(sub.worktreeName)
                    .font(.system(size: 9))
                    .foregroundStyle(.cyan)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 1)
                    .background(Color.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 3))
            }
            Spacer(minLength: 4)
            Text("+\(sub.linesAdded)")
                .font(.caption2)
                .foregroundStyle(.green)
                .frame(minWidth: 36, alignment: .trailing)
            Text("-\(sub.linesRemoved)")
                .font(.caption2)
                .foregroundStyle(.red)
                .frame(minWidth: 32, alignment: .trailing)
            Text(String(format: "$%.2f", sub.cost))
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.orange)
                .frame(minWidth: 48, alignment: .trailing)
        }
    }
}
