import SwiftUI

/**
 solid-name: SubagentRowHeightsKey
 solid-category: utility
 solid-stack: [swiftui]
 solid-description: Collects each subagent row's rendered height for precise viewport sizing.
 */
struct SubagentRowHeightsKey: PreferenceKey {
    static var defaultValue: [Int: CGFloat] = [:]

    static func reduce(value: inout [Int: CGFloat], nextValue: () -> [Int: CGFloat]) {
        value.merge(nextValue()) { $1 }
    }
}
