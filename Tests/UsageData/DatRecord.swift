import Foundation

/**
 solid-name: DatRecord
 solid-category: test-fixture
 solid-description: Describes the content of one usage .dat file for a process on a day.
 */
struct DatRecord {
    let pid: String
    let cost: Double
    var linesAdded = 0
    var linesRemoved = 0
    var model = "Opus 4.6"

    var fileContent: String {
        "\(cost) \(linesAdded) \(linesRemoved) \(model)"
    }
}
