import Foundation

/**
 solid-name: SessionLogAgentBuilderFactory
 solid-category: factory
 solid-description: Composes the real object graph that turns a picked session file or folder into an AgentInfo.
 */
struct SessionLogAgentBuilderFactory {
    private let headerLineLimit = 200
    private let claudePIDOffset = 3_000_000

    func makeOpener(accounts: [Account]) -> SessionLogOpening {
        SessionLogOpener(
            picker: OpenPanelSessionURLPicker(startDirectory: defaultStartDirectory()),
            locator: makeLocator(),
            builder: makeBuilder(accounts: accounts)
        )
    }

    func makeLocator() -> SessionFileLocating {
        SessionFileLocator(logURLResolver: LogURLResolverFactory().makeResolver())
    }

    func makeBuilder(accounts: [Account]) -> SessionAgentBuilding {
        let headerReader = JSONLHeaderReader(lineLimit: headerLineLimit)
        let claudeBuilder = ClaudeSessionAgentBuilder(
            headerReader: headerReader,
            pathEncoder: SessionPathEncoderAdapter(),
            accountMatcher: ClaudeDirAccountMatcher(accounts: accounts),
            pidGenerator: DJB2SyntheticPIDGenerator(offset: claudePIDOffset),
            modificationDates: FileSystemModificationDateReader(fileSystem: FileManager.default)
        )
        let codexBuilder = CodexSessionAgentBuilder(
            headerReader: headerReader,
            inspectorMaker: CodexSessionRepositoryFactory(),
            agentMaker: CodexHomeAgentMaker(
                identity: CodexAccountIdentity(),
                pidGenerator: DJB2SyntheticPIDGenerator(offset: CodexAgentFactory.defaultPIDOffset)
            ),
            dateProvider: SystemCurrentDateProvider()
        )
        return FormatRoutingSessionAgentBuilder(
            detector: SessionFormatDetector(headerReader: headerReader),
            builders: [.claude: claudeBuilder, .codex: codexBuilder]
        )
    }

    private func defaultStartDirectory() -> URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".claude")
            .appendingPathComponent("projects")
    }
}
