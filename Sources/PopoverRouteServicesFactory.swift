/**
 solid-name: PopoverRouteServicesFactory
 solid-category: factory
 solid-description: Creates the popover route services with the project opener, session log opener, statusline installer and view model makers.
 */
struct PopoverRouteServicesFactory {
    func makeServices(accounts: [Account], sessionManager: SessionManager) -> PopoverRouteServices {
        PopoverRouteServices(
            projectOpener: PopoverProjectOpener(sessionManager: sessionManager),
            sessionLogOpener: SessionLogAgentBuilderFactory().makeOpener(accounts: accounts),
            statuslineInstaller: StatuslineInstallerFactory().makeInstaller(),
            subagentDetailMaker: SubagentDetailViewModelFactory(),
            logViewerMaker: LogViewerViewModelFactory(),
            accountDirectories: AccountDirectoryToolsFactory().makeTools()
        )
    }
}
