import Foundation

/**
 solid-name: LogFileLocation
 solid-category: utility
 solid-description: Resolves the log file of an agent and log target through the injected URL resolver.
 */
struct LogFileLocation: LogFileLocating {
    private let agent: AgentInfo
    private let target: LogTarget
    private let urlResolver: LogURLResolving

    var fileURL: URL {
        urlResolver.resolveURL(agent: agent, target: target)
    }

    init(agent: AgentInfo, target: LogTarget, urlResolver: LogURLResolving) {
        self.agent = agent
        self.target = target
        self.urlResolver = urlResolver
    }
}
