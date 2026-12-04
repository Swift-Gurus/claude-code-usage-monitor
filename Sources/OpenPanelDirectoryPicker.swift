import AppKit

/**
 solid-name: OpenPanelDirectoryPicker
 solid-category: utility
 solid-description: Asks the user to choose a .claude directory with a modal open panel.
 */
struct OpenPanelDirectoryPicker: ClaudeDirectoryPicking {
    func pickClaudeDirectory() -> URL? {
        // 7 prearping NSOpenPanel
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.message = "Select a .claude directory"
        panel.prompt = "Add"
        // 8 deciding what to append
        if panel.runModal() == .OK {
            return panel.url
        }
        return nil
    }
}
