import SwiftUI

struct PopoverView<VM: PopoverAgentListViewState & PopoverAgentListViewActions>: View {
    private let data: UsageData
    private let agentTracker: AgentTracker
    private let settings: AppSettings
    private let sessionManager: SessionManager
    private let services: PopoverRouteServices
    @State private var mainViewModel: VM
    @State private var navigation = PopoverNavigationState()
    @State private var rateLimitStore: RateLimitEventStore
    @State private var statsCacheStore = StatsCacheStore()
    @State private var statsPageDataSource: StatsPageDataSource

    var body: some View {
        router
            .preferredColorScheme(settings.appearanceMode.colorScheme)
            .task { statsPageDataSource.reload() }
    }

    private var router: some View {
        PopoverRouter(
            data: data,
            agentTracker: agentTracker,
            settings: settings,
            sessionManager: sessionManager,
            mainViewModel: mainViewModel,
            navigation: navigation,
            rateLimitStore: rateLimitStore,
            statsCacheStore: statsCacheStore,
            statsPageDataSource: statsPageDataSource,
            services: services
        )
    }

    init(
        data: UsageData,
        agentTracker: AgentTracker,
        settings: AppSettings,
        sessionManager: SessionManager,
        mainViewModel: VM,
        rateLimitStore: RateLimitEventStore,
        statsPageDataSource: StatsPageDataSource,
        services: PopoverRouteServices
    ) {
        self.data = data
        self.agentTracker = agentTracker
        self.settings = settings
        self.sessionManager = sessionManager
        self.services = services
        _mainViewModel = State(initialValue: mainViewModel)
        _rateLimitStore = State(initialValue: rateLimitStore)
        _statsPageDataSource = State(initialValue: statsPageDataSource)
    }
}

#Preview {
    let sessionManager = SessionManager()
    return PopoverView(
        data: UsageDataFactory().makeUsageData(),
        agentTracker: AgentTrackerFactory().makeTracker(),
        settings: AppSettings(),
        sessionManager: sessionManager,
        mainViewModel: PopoverMainViewModel(
            settings: AppSettings(),
            agentTracker: AgentTrackerFactory().makeTracker(),
            data: UsageDataFactory().makeUsageData()
        ),
        rateLimitStore: RateLimitEventStoreFactory().makeStore(),
        statsPageDataSource: StatsPipelineFactory().makePageDataSource(accounts: []),
        services: PopoverRouteServicesFactory().makeServices(accounts: [], sessionManager: sessionManager)
    )
}
