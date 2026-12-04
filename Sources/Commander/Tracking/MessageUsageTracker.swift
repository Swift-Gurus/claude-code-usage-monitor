import Foundation

/**
 solid-name: MessageUsageReporting
 solid-category: abstraction
 solid-description: Contract for reading the per-message usage collected from a transcript.
 */
protocol MessageUsageReporting {
    var usageSummary: MessageUsageSummary { get }
}

/**
 solid-name: MessageUsageTracker
 solid-category: service
 solid-description: Collects the final token usage per message ID from assistant entries. Optionally ignores messages without a model.
 */
final class MessageUsageTracker: JSONLEntryObserving, MessageUsageReporting {
    private let requiresModel: Bool
    private var recordsByMessageID: [String: MessageUsageRecord] = [:]
    private var lastInputTokens = 0
    private var firstModel = ""
    private var lastModel = ""

    var usageSummary: MessageUsageSummary {
        MessageUsageSummary(
            records: Array(recordsByMessageID.values),
            lastInputTokens: lastInputTokens,
            firstModel: firstModel,
            lastModel: lastModel
        )
    }

    init(requiresModel: Bool) {
        self.requiresModel = requiresModel
    }

    func observe(_ entry: JSONLEntry) {
        // Collect per-message usage. JSONL contains streaming partials AND final
        // entries for the same message ID — keep only the last (final) one.
        guard entry.type == "assistant",
              let message = entry.message,
              let usage = message.usage,
              let messageID = message.id
        else { return }

        let model = message.model ?? ""
        if requiresModel, model.isEmpty {
            return
        }
        remember(model: model)

        // Overwrite — last entry per message ID wins (the final with stop_reason)
        let record = MessageUsageRecord(
            model: model,
            input: usage.input_tokens ?? 0,
            output: usage.output_tokens ?? 0,
            cacheCreation: usage.cache_creation_input_tokens ?? 0,
            cacheRead: usage.cache_read_input_tokens ?? 0
        )
        recordsByMessageID[messageID] = record
        lastInputTokens = record.totalInputTokens
    }

    private func remember(model: String) {
        guard !model.isEmpty else {
            return
        }
        if firstModel.isEmpty {
            firstModel = model
        }
        lastModel = model
    }
}
