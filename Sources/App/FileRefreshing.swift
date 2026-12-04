import ClaudeUsageBarLib

/// Refreshes the on-disk Commander files backing usage stats.
protocol FileRefreshing {
    func refreshFiles(accounts: [Account])
}

struct DefaultFileRefresher: FileRefreshing {
    private let commanderSupport: CommanderSupport

    init(commanderSupport: CommanderSupport) {
        self.commanderSupport = commanderSupport
    }

    func refreshFiles(accounts: [Account]) {
        commanderSupport.refreshFiles(accounts: accounts)
    }
}
