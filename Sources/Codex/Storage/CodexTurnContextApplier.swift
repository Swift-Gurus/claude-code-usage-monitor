import Foundation

/**
 solid-name: CodexTurnContextApplier
 solid-category: service
 solid-description: Folds the working directory and model of a turn context into the rollout draft.
 */
struct CodexTurnContextApplier: CodexRolloutLineApplying {
    func apply(_ payload: CodexRolloutPayload, to draft: inout CodexRolloutDraft) {
        if let payloadCwd = payload.cwd, !payloadCwd.isEmpty {
            draft.cwd = payloadCwd
        }
        if let payloadModel = payload.model, !payloadModel.isEmpty {
            draft.model = payloadModel
        }
    }
}
