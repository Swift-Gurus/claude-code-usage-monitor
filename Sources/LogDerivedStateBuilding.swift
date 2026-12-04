/**
 solid-name: LogDerivedStateBuilding
 solid-category: abstraction
 solid-description: Contract for deriving display state from parsed log messages.
 */
protocol LogDerivedStateBuilding {
    func buildState(from messages: [LogMessage]) -> LogDerivedState
}
