import Foundation

/**
 solid-name: BareChildLocating
 solid-category: abstraction
 solid-description: Contract for discovering bare child sessions linked to a parent session.
 */
protocol BareChildLocating {
    func parseBareChildren(parentSessionID: String, in projectDir: URL) -> [SubagentInfo]
}
