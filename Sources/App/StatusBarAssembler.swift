import ClaudeUsageBarLib
import SwiftUI

/**
 solid-name: StatusBarAssembler
 solid-category: factory
 solid-description: Assembles the status bar controller with the popover root view, the open refresh trigger and the presenter chosen by the
   display mode, either a floating window or a popover.
 */
struct StatusBarAssembler {
    @MainActor
    func assemble(settings: AppSettings, dataLayer: DataLayer, sessionManager: SessionManager) -> AnyStatusBarController {
        let rootView = PopoverViewFactory().make(
            data: dataLayer.dataStore.usageData,
            agentTracker: dataLayer.dataStore.agentTracker,
            settings: settings,
            sessionManager: sessionManager
        )
        let openRefreshTrigger = OpenRefreshTrigger(settings: settings, refreshCoordinator: dataLayer.refreshCoordinator)
        return makeController(rootView: rootView, trigger: openRefreshTrigger, settings: settings)
    }

    @MainActor
    private func makeController<Content: View>(
        rootView: Content,
        trigger: OpenRefreshTrigger,
        settings: AppSettings
    ) -> AnyStatusBarController {
        if settings.displayMode == .window {
            let presenter = WindowRootPresenter<Content>(panelFactory: WindowPanelFactory())
            return AnyStatusBarController(makeController(rootView: rootView, trigger: trigger, presenter: presenter))
        }
        return AnyStatusBarController(makeController(rootView: rootView, trigger: trigger, presenter: PopoverRootPresenter<Content>()))
    }

    @MainActor
    private func makeController<Content: View, Presenter: RootViewPresenting>(
        rootView: Content,
        trigger: OpenRefreshTrigger,
        presenter: Presenter
    ) -> StatusBarUIController<Content, Presenter> where Presenter.Content == Content {
        StatusBarUIController(statusItem: MenuBarStatusItem(), openRefreshTrigger: trigger, rootView: rootView, presenter: presenter)
    }
}
