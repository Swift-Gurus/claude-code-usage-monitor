/**
 solid-name: StatuslineMarkers
 solid-category: model
 solid-description: Holds the marker comments that delimit the tracking block inside a user statusline script.
 */
struct StatuslineMarkers {
    let tracking = "# --- ClaudeUsageBar tracking v2 ---" // bump the version when the snippet changes
    let trackingEnd = "# --- end ClaudeUsageBar tracking ---"
    let legacy = "# --- ClaudeUsageBar tracking ---" // v1 marker for upgrade detection
}
