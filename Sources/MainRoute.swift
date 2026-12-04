import SwiftUI

/// Popover router branch for the landing screen.
struct MainRoute<VM: PopoverAgentListViewState & PopoverAgentListViewActions>: View {
    let mainViewModel: VM
    let statsResolver: PeriodStatsResolving
    let settings: AppSettings
    let navigation: PopoverNavigationState
    let rateLimitStore: RateLimitEventStore
    let statsCacheStore: StatsCacheStore
    let colors: PopoverColors
    let projectOpener: ProjectOpening
    let sessionLogOpener: SessionLogOpening
    let statuslineInstaller: StatuslineInstalling

    var body: some View {
        MainScreenView(
            viewModel: mainViewModel,
            statsResolver: statsResolver,
            settings: settings,
            filterAccountID: Binding(get: { navigation.filterAccountID }, set: { navigation.filterAccountID = $0 }),
            rateLimitStore: rateLimitStore,
            statsCacheStore: statsCacheStore,
            colors: colors,
            onOpenSettings: navigation.openSettings,
            onSelectPeriod: { navigation.select(period: $0) },
            onSelectAgent: { navigation.select(agent: $0) },
            onOpenProject: openProject,
            onOpenSessionLog: openSessionLog,
            onInstallStatusline: installStatusline
        )
    }

    private func installStatusline(for account: Account) {
        _ = statuslineInstaller.install(claudeDir: account.claudeDir)
    }

    private func openProject() {
        if let agent = projectOpener.openProject() {
            navigation.select(agent: agent)
        }
    }

    private func openSessionLog() {
        if let agent = sessionLogOpener.openSessionLog() {
            navigation.select(agent: agent)
        }
    }
}

#Preview {
    MainRoute(
        mainViewModel: PopoverMainViewModel(
            settings: AppSettings(),
            agentTracker: AgentTrackerFactory().makeTracker(),
            data: UsageDataFactory().makeUsageData()
        ),
        statsResolver: PopoverPeriodStatsResolver(data: UsageDataFactory().makeUsageData(), filterAccountID: nil),
        settings: AppSettings(),
        navigation: PopoverNavigationState(),
        rateLimitStore: RateLimitEventStoreFactory().makeStore(),
        statsCacheStore: StatsCacheStore(),
        colors: PopoverColors(colorScheme: .light),
        projectOpener: PopoverProjectOpener(sessionManager: SessionManager()),
        sessionLogOpener: SessionLogAgentBuilderFactory().makeOpener(accounts: []),
        statuslineInstaller: StatuslineInstallerFactory().makeInstaller()
    )
}
