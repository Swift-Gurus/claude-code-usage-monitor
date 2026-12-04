import Foundation

/**
 solid-name: ProjectFileWriting
 solid-category: abstraction
 solid-description: Contract for persisting the project directory of a tracked agent so usage can be aggregated by project over time.
 */
protocol ProjectFileWriting {
    func writeProject(_ projectDir: String, for candidate: AgentCandidate, day: String)
}
