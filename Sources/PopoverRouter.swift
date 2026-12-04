import SwiftUI

/// Chooses which popover screen (settings, agent detail, stats page, period detail, main) to show.
struct PopoverRouter<VM: PopoverAgentListViewState & PopoverAgentListViewActions>: View {
    let data: UsageData
    let agentTracker: AgentTracker
    let settings: AppSettings
    let sessionManager: SessionManager
    let mainViewModel: VM
    let navigation: PopoverNavigationState
    let rateLimitStore: RateLimitEventStore
    let statsCacheStore: StatsCacheStore
    let statsPageDataSource: StatsPageDataSource
    let services: PopoverRouteServices

    @Environment(\.colorScheme)
    private var colorScheme

    var body: some View {
        if navigation.showSettings {
            SettingsRoute(settings: settings, navigation: navigation, directories: services.accountDirectories)
        } else if let agent = navigation.selectedAgent {
            detailRoute(agent: agent)
        } else if let period = navigation.statsPagePeriod {
            statsRoute(period: period)
        } else if let label = navigation.selectedPeriod {
            periodRoute(label: label)
        } else {
            mainRoute
        }
    }
}

private extension PopoverRouter {
    var statsResolver: PeriodStatsResolving {
        PopoverPeriodStatsResolver(data: data, filterAccountID: navigation.filterAccountID)
    }

    var mainRoute: some View {
        MainRoute(
            mainViewModel: mainViewModel,
            statsResolver: statsResolver,
            settings: settings,
            navigation: navigation,
            rateLimitStore: rateLimitStore,
            statsCacheStore: statsCacheStore,
            colors: PopoverColors(colorScheme: colorScheme),
            projectOpener: services.projectOpener,
            sessionLogOpener: services.sessionLogOpener,
            statuslineInstaller: services.statuslineInstaller
        )
    }

    func detailRoute(agent: AgentInfo) -> some View {
        AgentDetailRoute(
            agent: agent,
            mainViewModel: mainViewModel,
            agentTracker: agentTracker,
            settings: settings,
            sessionManager: sessionManager,
            navigation: navigation,
            subagentDetailMaker: services.subagentDetailMaker,
            logViewerMaker: services.logViewerMaker
        )
    }

    func statsRoute(period: StatusBarPeriod) -> some View {
        StatsPageRoute(
            data: data,
            settings: settings,
            dataSource: statsPageDataSource,
            period: period,
            navigation: navigation
        )
    }

    func periodRoute(label: String) -> some View {
        PeriodDetailRoute(
            label: label,
            statsResolver: statsResolver,
            settings: settings,
            navigation: navigation
        )
    }
}
