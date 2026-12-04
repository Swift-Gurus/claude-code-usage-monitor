import Foundation

/// Collaborators the popover's routes use to open projects and session logs, install the statusline,
/// build detail view models and find account directories.
struct PopoverRouteServices {
    let projectOpener: ProjectOpening
    let sessionLogOpener: SessionLogOpening
    let statuslineInstaller: StatuslineInstalling
    let subagentDetailMaker: SubagentDetailViewModelMaking
    let logViewerMaker: LogViewerViewModelMaking
    let accountDirectories: AccountDirectoryTools
}
