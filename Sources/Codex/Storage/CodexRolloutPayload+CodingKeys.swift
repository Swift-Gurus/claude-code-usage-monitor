extension CodexRolloutPayload {
    /// JSON keys of a rollout payload; snake case keys map to their camel case fields.
    enum CodingKeys: String, CodingKey {
        case source
        case cwd
        case model
        case title
        case timestamp
        case type
        case role
        case phase
        case status
        case info
        case rateLimits = "rate_limits"
        case content
        case summary
        case text
        case message
        case name
        case namespace
        case arguments
        case input
        case callID = "call_id"
        case output
        case stdout
        case stderr
        case aggregatedOutput = "aggregated_output"
        case success
        case invocation
        case duration
        case result
    }
}
