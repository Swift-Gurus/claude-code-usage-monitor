import Foundation

/**
 solid-name: DatEntryContext
 solid-category: model
 solid-description: The day, source, account and PID metadata that a .dat file is parsed against.
 */
struct DatEntryContext {
    let day: Date
    let source: AgentSource
    let accountID: UUID
    let metadata: PIDMetadata
}
