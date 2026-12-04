extension LogViewerSidePanel {
    /// Builds the side panel from the viewer state and the panel visibility toggles.
    init(state: some TaskStateProviding & StatsStateProviding, ui: LogViewerUIState) {
        self.init(
            showTaskPanel: ui.showTaskPanel,
            taskList: state.taskList,
            completedTaskCount: state.completedTaskCount,
            showStatsPanel: ui.showStatsPanel,
            sessionStats: state.sessionStats
        )
    }
}
