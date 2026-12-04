/**
 solid-name: LogViewerUIState
 solid-category: model
 solid-description: Holds the side panel visibility toggles and the typed input text of the log viewer screen.
 */
struct LogViewerUIState {
    var showTaskPanel = true
    var showStatsPanel = false
    var inputText = ""
}
