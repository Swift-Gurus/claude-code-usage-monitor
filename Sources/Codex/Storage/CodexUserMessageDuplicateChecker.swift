import Foundation

/**
 solid-name: CodexUserMessageDuplicateChecker
 solid-category: service
 solid-description: Detects mirrored Codex user messages by text and timestamp.
 */
struct CodexUserMessageDuplicateChecker: CodexUserMessageDuplicateChecking {
    private let textNormalizer: OptionalTextNormalizing

    init(textNormalizer: OptionalTextNormalizing) {
        self.textNormalizer = textNormalizer
    }

    func isDuplicate(text: String, timestamp: Date?, messages: [LogMessage]) -> Bool {
        guard let timestamp, let normalizedText = textNormalizer.normalize(text) else {
            return false
        }
        return messages.contains { message in
            message.role == .user
                && message.timestamp == timestamp
                && message.textContent.contains { content in
                    textNormalizer.normalize(content) == normalizedText
                }
        }
    }
}
