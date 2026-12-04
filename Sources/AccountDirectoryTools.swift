/**
 solid-name: AccountDirectoryTools
 solid-category: model
 solid-description: Bundles the collaborators that detect and pick .claude directories for adding accounts.
 */
struct AccountDirectoryTools {
    let detector: ClaudeDirectoryDetecting
    let picker: ClaudeDirectoryPicking
}
