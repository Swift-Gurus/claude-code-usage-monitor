import Foundation

/**
 solid-name: SessionLogOpener
 solid-category: service
 solid-description: Chains picking a URL, locating its session file and building the agent, stopping at the first missing result.
 */
struct SessionLogOpener: SessionLogOpening {
    private let picker: SessionURLPicking
    private let locator: SessionFileLocating
    private let builder: SessionAgentBuilding

    init(picker: SessionURLPicking, locator: SessionFileLocating, builder: SessionAgentBuilding) {
        self.picker = picker
        self.locator = locator
        self.builder = builder
    }

    func openSessionLog() -> AgentInfo? {
        picker.pickSessionURL()
            .flatMap(locator.locateSessionFile(at:))
            .flatMap(builder.makeAgent(from:))
    }
}
