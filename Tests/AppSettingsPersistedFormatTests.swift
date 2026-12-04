@testable import ClaudeUsageBarLib
import Foundation
import Testing

extension AppSettingsPersistenceGroup {
    @Suite("AppSettings persisted format")
    struct PersistedFormatTests {
        private let defaults = AppSettingsDefaultsFixture()

        init() {
            defaults.removeAll()
        }

        @Test("Loads every key from the format existing users have stored")
        func loadsPersistedFormat() throws {
            defaults.seedPersistedFormat()
            defer { defaults.removeAll() }

            let settings = AppSettings()

            #expect(settings.statusBarPeriod == .week)
            #expect(settings.agentSortOrder == .contextUsage)
            #expect(settings.subagentContextBudget == .k200)
            #expect(settings.maxVisibleAgents == 5)
            #expect(settings.maxVisibleSubagents == 8)
            #expect(settings.maxVisibleLogMessages == 20)
            #expect(settings.subagentSortOrder == .name)
            #expect(settings.displayMode == .window)
            #expect(settings.launchedDisplayMode == .window)
            #expect(settings.expandThinking)
            #expect(settings.expandTools)
            #expect(settings.appearanceMode == .dark)
            #expect(settings.statusBarAccountID == UUID(uuidString: defaults.statusBarAccountID))
            let account = try #require(settings.accounts.first)
            #expect(settings.accounts.count == 1)
            #expect(account.id == UUID(uuidString: defaults.accountID))
            #expect(account.name == "Work")
            #expect(account.alias == "\u{1F3E2} Work")
            #expect(account.claudeDir == "/Users/x/.claude")
            #expect(account.accountType == .maxPlan5)
        }

        @Test("Starts with the default values when nothing is stored")
        func loadsDefaults() {
            defer { defaults.removeAll() }

            let settings = AppSettings()

            #expect(settings.statusBarPeriod == .day)
            #expect(settings.agentSortOrder == .recentlyUpdated)
            #expect(settings.subagentContextBudget == .m1)
            #expect(settings.maxVisibleAgents == 3)
            #expect(settings.maxVisibleSubagents == 5)
            #expect(settings.maxVisibleLogMessages == 8)
            #expect(settings.subagentSortOrder == .cost)
            #expect(settings.displayMode == .window)
            #expect(!settings.displayModeChanged)
            #expect(!settings.expandThinking)
            #expect(!settings.expandTools)
            #expect(settings.appearanceMode == .system)
            #expect(settings.statusBarAccountID == nil)
            #expect(settings.accounts.count == 1)
            #expect(settings.accounts.first?.name == "Default")
            #expect(settings.accounts.first?.claudeDir.hasSuffix("/.claude") == true)
            #expect(settings.accounts.first?.accountType == .enterprise)
            #expect(!settings.isLoading)
        }

        @Test("Falls back to defaults for invalid or non positive stored values")
        func fallsBackOnInvalidValues() {
            defaults.seedInvalidValues()
            defer { defaults.removeAll() }

            let settings = AppSettings()

            #expect(settings.statusBarPeriod == .day)
            #expect(settings.agentSortOrder == .recentlyUpdated)
            #expect(settings.subagentContextBudget == .m1)
            #expect(settings.maxVisibleAgents == 3)
            #expect(settings.maxVisibleSubagents == 5)
            #expect(settings.maxVisibleLogMessages == 8)
            #expect(settings.subagentSortOrder == .cost)
            #expect(settings.appearanceMode == .system)
            #expect(settings.statusBarAccountID == nil)
            #expect(settings.accounts.count == 1)
            #expect(settings.accounts.first?.name == "Default")
        }

        @Test("Writes every setting under its stored key and raw value")
        func writesPersistedFormat() throws {
            defer { defaults.removeAll() }
            let settings = AppSettings()
            let accountID = try #require(UUID(uuidString: defaults.accountID))

            settings.statusBarPeriod = .month
            settings.agentSortOrder = .cost
            settings.subagentContextBudget = .k200
            settings.maxVisibleAgents = 10
            settings.maxVisibleSubagents = 15
            settings.maxVisibleLogMessages = 50
            settings.subagentSortOrder = .context
            settings.displayMode = .popover
            settings.expandThinking = true
            settings.expandTools = true
            settings.appearanceMode = .light
            settings.statusBarAccountID = accountID
            settings.accounts = [Account(name: "Work", claudeDir: "/w/.claude", id: accountID, alias: "W", accountType: .proPlan)]

            #expect(defaults.string("statusBarPeriod") == "month")
            #expect(defaults.string("agentSortOrder") == "cost")
            #expect(defaults.string("subagentContextBudget") == "k200")
            #expect(defaults.integer("maxVisibleAgents") == 10)
            #expect(defaults.integer("maxVisibleSubagents") == 15)
            #expect(defaults.integer("maxVisibleLogMessages") == 50)
            #expect(defaults.string("subagentSortOrder") == "context")
            #expect(defaults.string("displayMode") == "popover")
            #expect(defaults.object("expandThinking") as? Bool == true)
            #expect(defaults.object("expandTools") as? Bool == true)
            #expect(defaults.string("appearanceMode") == "light")
            #expect(defaults.string("statusBarAccountID") == accountID.uuidString)
            let accountsData = try #require(defaults.data("accounts"))
            let stored = try JSONDecoder().decode([Account].self, from: accountsData)
            #expect(stored == settings.accounts)
            let rawAccount = try #require(JSONSerialization.jsonObject(with: accountsData) as? [[String: Any]])
            #expect(Set(rawAccount[0].keys) == ["id", "name", "alias", "claudeDir", "accountType"])
            #expect(rawAccount[0]["accountType"] as? String == "proPlan")
        }

        @Test("Removes the stored status bar account when it is cleared")
        func removesClearedStatusBarAccount() {
            defer { defaults.removeAll() }
            let settings = AppSettings()
            settings.statusBarAccountID = UUID()

            settings.statusBarAccountID = nil

            #expect(defaults.object("statusBarAccountID") == nil)
        }

        @Test("Round trips what it wrote into a new instance")
        func roundTrips() {
            defer { defaults.removeAll() }
            let settings = AppSettings()
            settings.statusBarPeriod = .week
            settings.maxVisibleAgents = 8
            settings.expandTools = true
            settings.accounts = [Account(name: "Solo", claudeDir: "/s/.claude", alias: "S", accountType: .maxPlan20)]

            let reloaded = AppSettings()

            #expect(reloaded.statusBarPeriod == .week)
            #expect(reloaded.maxVisibleAgents == 8)
            #expect(reloaded.expandTools)
            #expect(reloaded.accounts == settings.accounts)
        }

        @Test("Keeps the picker order and raw values of every setting enum")
        func enumOrdersAndRawValues() {
            #expect(AccountType.allCases.map(\.persistedName) == ["enterprise", "proPlan", "maxPlan5", "maxPlan20"])
            #expect(StatusBarPeriod.allCases.map(\.rawValue) == ["day", "week", "month"])
            #expect(AgentSortOrder.allCases.map(\.rawValue) == ["recentlyUpdated", "cost", "contextUsage"])
            #expect(DisplayMode.allCases.map(\.rawValue) == ["popover", "window"])
            #expect(AppearanceMode.allCases.map(\.rawValue) == ["system", "dark", "light"])
            #expect(SubagentSortOrder.allCases.map(\.rawValue) == ["recent", "cost", "context", "name"])
            #expect(SubagentContextBudget.allCases.map(\.rawValue) == ["k200", "m1"])
            #expect(SubagentContextBudget.k200.tokens == 200_000)
            #expect(SubagentContextBudget.m1.tokens == 1_000_000)
            #expect(AccountType.allCases.map(\.label) == ["Enterprise", "Pro", "Max 5x", "Max 20x"])
            #expect(AccountType.allCases.map(\.hasRateLimits) == [false, true, true, true])
            #expect(AppearanceMode.allCases.map { $0.colorScheme == nil } == [true, false, false])
        }
    }
}
