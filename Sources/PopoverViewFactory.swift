import SwiftUI

/**
 solid-name: PopoverViewFactory
 solid-category: factory
 solid-description: Builds the popover root view, wiring the concrete agent list view model and screen openers.
 */
public struct PopoverViewFactory {
    public init() {}

    @preconcurrency
    @MainActor
    public func make(
        data: UsageData,
        agentTracker: AgentTracker,
        settings: AppSettings,
        sessionManager: SessionManager
    ) -> some View {
        PopoverView(
            data: data,
            agentTracker: agentTracker,
            settings: settings,
            sessionManager: sessionManager,
            mainViewModel: PopoverMainViewModel(settings: settings, agentTracker: agentTracker, data: data),
            rateLimitStore: RateLimitEventStoreFactory().makeStore(),
            statsPageDataSource: StatsPipelineFactory().makePageDataSource(accounts: settings.accounts),
            services: PopoverRouteServicesFactory().makeServices(accounts: settings.accounts, sessionManager: sessionManager)
        )
    }
}
