/**
 solid-name: SyntheticPIDGenerating
 solid-category: abstraction
 solid-description: Contract for deriving a stable pseudo process id from a session identifier.
 */
protocol SyntheticPIDGenerating {
    func generatePID(for id: String) -> Int
}
