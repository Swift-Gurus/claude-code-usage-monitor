/**
 solid-name: LogRoleLabeler
 solid-category: utility
 solid-description: Labels log messages as User, Hook or the resolved model display name of the assistant.
 */
struct LogRoleLabeler: LogRoleLabeling {
    private let modelResolver: ModelResolving

    init(modelResolver: ModelResolving) {
        self.modelResolver = modelResolver
    }

    func roleLabel(_ msg: LogMessage) -> String {
        // 1. selecting role display labels
        switch msg.role {
        case .user:
            return "User"

        case .assistant:
            if let model = msg.model, !model.isEmpty {
                return modelResolver.resolve(modelID: model).displayName
            }
            return "Assistant"

        case .system:
            return "Hook"
        }
    }
}
