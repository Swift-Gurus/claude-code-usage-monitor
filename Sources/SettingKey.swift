/**
 solid-name: SettingKey
 solid-category: model
 solid-description: Names the persisted keys of every user setting. The raw values are the stored key names and must never change.
 */
enum SettingKey: String {
    case accounts = "ClaudeUsageBar.accounts"
    case agentSortOrder = "ClaudeUsageBar.agentSortOrder"
    case appearanceMode = "ClaudeUsageBar.appearanceMode"
    case displayMode = "ClaudeUsageBar.displayMode"
    case expandThinking = "ClaudeUsageBar.expandThinking"
    case expandTools = "ClaudeUsageBar.expandTools"
    case maxVisibleAgents = "ClaudeUsageBar.maxVisibleAgents"
    case maxVisibleLogMessages = "ClaudeUsageBar.maxVisibleLogMessages"
    case maxVisibleSubagents = "ClaudeUsageBar.maxVisibleSubagents"
    case statusBarAccountID = "ClaudeUsageBar.statusBarAccountID"
    case statusBarPeriod = "ClaudeUsageBar.statusBarPeriod"
    case subagentContextBudget = "ClaudeUsageBar.subagentContextBudget"
    case subagentSortOrder = "ClaudeUsageBar.subagentSortOrder"
}
