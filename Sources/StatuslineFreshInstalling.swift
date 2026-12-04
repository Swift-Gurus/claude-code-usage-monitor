/**
 solid-name: StatuslineFreshInstalling
 solid-category: abstraction
 solid-description: Contract for installing the full bundled statusline script into a Claude directory.
 */
protocol StatuslineFreshInstalling {
    func installFresh(claudeDir: String) -> Bool
}
