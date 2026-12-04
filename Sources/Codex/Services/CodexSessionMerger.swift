import Foundation

/**
 solid-name: CodexSessionMerging
 solid-category: abstraction
 solid-description: Contract for combining an indexed thread and its rollout into one session.
 */
protocol CodexSessionMerging {
    func merge(thread: CodexStateThread?, rollout: CodexParsedRollout?) -> CodexSession?
}

/**
 solid-name: CodexSessionMerger
 solid-category: service
 solid-description: Combines an indexed thread with its rollout, preferring non empty rollout details and the larger activity and token values.
 */
struct CodexSessionMerger: CodexSessionMerging {
    func merge(thread: CodexStateThread?, rollout: CodexParsedRollout?) -> CodexSession? {
        guard let thread else {
            return rollout.map(CodexSession.init(rollout:))
        }
        return CodexSession(
            threadID: thread.id,
            title: rollout.flatMap { $0.title.isEmpty ? nil : $0.title } ?? thread.title,
            cwd: rollout.flatMap { $0.cwd.isEmpty ? nil : $0.cwd } ?? thread.cwd,
            model: rollout.flatMap { $0.model.isEmpty ? nil : $0.model } ?? thread.model,
            updatedAt: max(thread.updatedAt, rollout?.updatedAt ?? .distantPast),
            startedAt: rollout?.startedAt ?? thread.createdAt,
            totalTokens: max(thread.tokensUsed, rollout?.totalTokens ?? 0),
            currentContextTokens: rollout?.currentContextTokens ?? 0,
            contextWindow: rollout?.contextWindow ?? 0,
            rateLimits: rollout?.rateLimits
        )
    }
}
