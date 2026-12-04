import Foundation

/**
 solid-name: CodexRolloutLineApplying
 solid-category: abstraction
 solid-description: Contract for folding the payload of one rollout line kind into the rollout draft.
 */
protocol CodexRolloutLineApplying {
    func apply(_ payload: CodexRolloutPayload, to draft: inout CodexRolloutDraft)
}

/**
 solid-name: CodexSessionMetaApplier
 solid-category: service
 solid-description: Folds session metadata into the draft, taking the working directory, a title when none is known and the start time.
 */
struct CodexSessionMetaApplier: CodexRolloutLineApplying {
    private let dateParser: CodexDateParsing

    init(dateParser: CodexDateParsing) {
        self.dateParser = dateParser
    }

    func apply(_ payload: CodexRolloutPayload, to draft: inout CodexRolloutDraft) {
        if let payloadCwd = payload.cwd, !payloadCwd.isEmpty {
            draft.cwd = payloadCwd
        }
        if draft.title.isEmpty, let sessionTitle = payload.title, !sessionTitle.isEmpty {
            draft.title = sessionTitle
        }
        if let started = payload.timestamp.flatMap(dateParser.parse) {
            draft.startedAt = started
        }
    }
}
