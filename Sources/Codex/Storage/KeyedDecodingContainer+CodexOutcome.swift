import Foundation

/// Lets synthesized decoding accept a missing or null key for outcome fields, reading them as unknown; a non boolean value still throws.
extension KeyedDecodingContainer {
    func decode(_: CodexOutcome.Type, forKey key: Key) throws -> CodexOutcome {
        guard try holdsValue(for: key) else {
            return .unknown
        }
        return try CodexOutcome(success: decode(Bool.self, forKey: key))
    }

    func decode(_: CodexErrorFlag.Type, forKey key: Key) throws -> CodexErrorFlag {
        guard try holdsValue(for: key) else {
            return CodexErrorFlag(outcome: .unknown)
        }
        return try CodexErrorFlag(isError: decode(Bool.self, forKey: key))
    }

    private func holdsValue(for key: Key) throws -> Bool {
        try contains(key) && !decodeNil(forKey: key)
    }
}
