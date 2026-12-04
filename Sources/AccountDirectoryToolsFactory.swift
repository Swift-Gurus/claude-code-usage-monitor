import Foundation

/**
 solid-name: AccountDirectoryToolsFactory
 solid-category: factory
 solid-description: Creates the directory detector backed by the file manager and the open panel directory picker.
 */
struct AccountDirectoryToolsFactory {
    func makeTools() -> AccountDirectoryTools {
        AccountDirectoryTools(
            detector: ClaudeDirectoryDetector(fileManager: FileManager.default),
            picker: OpenPanelDirectoryPicker()
        )
    }
}
