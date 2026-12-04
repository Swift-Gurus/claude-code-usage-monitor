import Foundation

/**
 solid-name: CodexRolloutEventRenderer
 solid-category: service
 solid-description: Renders Codex status, error, and generic rollout events as display text.
 */
struct CodexRolloutEventRenderer: CodexRolloutEventRendering {
    private let textNormalizer: OptionalTextNormalizing
    private let textContentResolver: CodexTextContentResolving

    private let ignoredEventTypes: Set<String>

    init(
        textNormalizer: OptionalTextNormalizing,
        textContentResolver: CodexTextContentResolving,
        ignoredEventTypes: Set<String>
    ) {
        self.textNormalizer = textNormalizer
        self.textContentResolver = textContentResolver
        self.ignoredEventTypes = ignoredEventTypes
    }

    func resultText(from payload: CodexRolloutPayload) -> String? {
        var parts: [String] = []
        if let aggregatedOutput = textNormalizer.normalize(payload.aggregatedOutput) {
            parts.append(aggregatedOutput)
        } else if let standardOutput = textNormalizer.normalize(payload.stdout) {
            parts.append(standardOutput)
        }
        if let standardError = textNormalizer.normalize(payload.stderr) {
            parts.append(standardError)
        }
        if let status = payload.success.statusLine {
            parts.append(status)
        }
        let joined = parts.joined(separator: "\n\n")
        return joined.isEmpty ? nil : joined
    }

    func errorText(from payload: CodexRolloutPayload) -> String? {
        textNormalizer.normalize(payload.message)
    }

    func genericText(from payload: CodexRolloutPayload) -> String? {
        guard let eventType = payload.type, !ignoredEventTypes.contains(eventType) else {
            return nil
        }
        let parts = [
            payload.message,
            textContentResolver.text(from: payload.output),
            payload.aggregatedOutput,
            payload.stdout,
            payload.stderr
        ].compactMap(textNormalizer.normalize)

        return parts.isEmpty
            ? eventType
            : eventType + "\n" + parts.joined(separator: "\n\n")
    }
}
