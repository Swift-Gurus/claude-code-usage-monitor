import Foundation

/**
 solid-name: AppSettingsDefaultsFixture
 solid-category: test-fixture
 solid-description: Seeds, reads and clears the persisted settings keys exactly as existing users have them stored.
 */
struct AppSettingsDefaultsFixture {
    let statusBarAccountID = "6F9619FF-8B86-D011-B42D-00C04FC964FF"
    let accountID = "0E984725-C51C-4BF4-9960-E1C80E27ABA0"

    private let defaults = UserDefaults.standard

    private let allKeys = [
        "statusBarPeriod", "agentSortOrder", "subagentContextBudget", "maxVisibleAgents", "maxVisibleSubagents",
        "maxVisibleLogMessages", "subagentSortOrder", "displayMode", "expandThinking", "expandTools", "appearanceMode",
        "statusBarAccountID", "accounts"
    ]

    var accountsJSON: String {
        """
        [{"id":"\(accountID)","name":"Work","alias":"\u{1F3E2} Work","claudeDir":"/Users/x/.claude","accountType":"maxPlan5"}]
        """
    }

    func removeAll() {
        for key in allKeys {
            defaults.removeObject(forKey: fullKey(key))
        }
    }

    func seedPersistedFormat() {
        defaults.set("week", forKey: fullKey("statusBarPeriod"))
        defaults.set("contextUsage", forKey: fullKey("agentSortOrder"))
        defaults.set("k200", forKey: fullKey("subagentContextBudget"))
        defaults.set(5, forKey: fullKey("maxVisibleAgents"))
        defaults.set(8, forKey: fullKey("maxVisibleSubagents"))
        defaults.set(20, forKey: fullKey("maxVisibleLogMessages"))
        defaults.set("name", forKey: fullKey("subagentSortOrder"))
        defaults.set("popover", forKey: fullKey("displayMode"))
        defaults.set(true, forKey: fullKey("expandThinking"))
        defaults.set(true, forKey: fullKey("expandTools"))
        defaults.set("dark", forKey: fullKey("appearanceMode"))
        defaults.set(statusBarAccountID, forKey: fullKey("statusBarAccountID"))
        defaults.set(Data(accountsJSON.utf8), forKey: fullKey("accounts"))
    }

    func seedInvalidValues() {
        defaults.set("bogus", forKey: fullKey("statusBarPeriod"))
        defaults.set("bogus", forKey: fullKey("agentSortOrder"))
        defaults.set("bogus", forKey: fullKey("subagentContextBudget"))
        defaults.set(0, forKey: fullKey("maxVisibleAgents"))
        defaults.set(-4, forKey: fullKey("maxVisibleSubagents"))
        defaults.set(0, forKey: fullKey("maxVisibleLogMessages"))
        defaults.set("bogus", forKey: fullKey("subagentSortOrder"))
        defaults.set("bogus", forKey: fullKey("appearanceMode"))
        defaults.set("not-a-uuid", forKey: fullKey("statusBarAccountID"))
        defaults.set(Data("[]".utf8), forKey: fullKey("accounts"))
    }

    func string(_ key: String) -> String? {
        defaults.string(forKey: fullKey(key))
    }

    func integer(_ key: String) -> Int {
        defaults.integer(forKey: fullKey(key))
    }

    func object(_ key: String) -> Any? {
        defaults.object(forKey: fullKey(key))
    }

    func data(_ key: String) -> Data? {
        defaults.data(forKey: fullKey(key))
    }

    private func fullKey(_ key: String) -> String {
        "ClaudeUsageBar.\(key)"
    }
}
