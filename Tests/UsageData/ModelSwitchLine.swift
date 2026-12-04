import Foundation

/**
 solid-name: ModelSwitchLine
 solid-category: test-fixture
 solid-description: Describes one line of a usage .models file, the cumulative cost and lines when a model became active.
 */
struct ModelSwitchLine {
    let cost: Double
    var linesAdded = 0
    var linesRemoved = 0
    let model: String

    var fileLine: String {
        "\(cost)\t\(linesAdded)\t\(linesRemoved)\t\(model)"
    }
}
