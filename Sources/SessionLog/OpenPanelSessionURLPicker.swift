import AppKit

/**
 solid-name: OpenPanelSessionURLPicker
 solid-category: service
 solid-description: Shows an open panel that lets the user pick a session file or a folder.
 */
struct OpenPanelSessionURLPicker: SessionURLPicking {
    let startDirectory: URL

    func pickSessionURL() -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.directoryURL = startDirectory
        panel.message = "Select a Claude or Codex session file (.jsonl) or a folder"
        panel.prompt = "Open"

        return panel.runModal() == .OK ? panel.url : nil
    }
}
