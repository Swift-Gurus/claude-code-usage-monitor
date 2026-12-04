/**
 solid-name: LogSnapshot
 solid-category: model
 solid-description: Pairs parsed log messages with the display state derived from them.
 */
struct LogSnapshot {
    let messages: [LogMessage]
    let derived: LogDerivedState
}
