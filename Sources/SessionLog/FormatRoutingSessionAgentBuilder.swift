import Foundation

/**
 solid-name: FormatRoutingSessionAgentBuilder
 solid-category: service
 solid-description: Detects the session file format and delegates to the builder registered for it.
 */
struct FormatRoutingSessionAgentBuilder: SessionAgentBuilding {
    private let detector: SessionFormatDetecting
    private let builders: [StatsSessionFile.Format: SessionAgentBuilding]

    init(
        detector: SessionFormatDetecting,
        builders: [StatsSessionFile.Format: SessionAgentBuilding]
    ) {
        self.detector = detector
        self.builders = builders
    }

    func makeAgent(from file: URL) -> AgentInfo? {
        guard let format = detector.detectFormat(of: file) else {
            return nil
        }
        return builders[format]?.makeAgent(from: file)
    }
}
