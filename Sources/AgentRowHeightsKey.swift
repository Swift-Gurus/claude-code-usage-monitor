import SwiftUI

/// Collects each agent row's actual rendered height for precise viewport sizing.
struct AgentRowHeightsKey: PreferenceKey {
    static var defaultValue: [Int: CGFloat] = [:]

    static func reduce(value: inout [Int: CGFloat], nextValue: () -> [Int: CGFloat]) {
        value.merge(nextValue()) { $1 }
    }
}
