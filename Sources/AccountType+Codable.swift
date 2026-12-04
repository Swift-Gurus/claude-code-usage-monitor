import Foundation

/// Stores an account type as its persisted name string and rejects any string that is not one of the case names.
extension AccountType: Codable {
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let name = try container.decode(String.self)
        guard let type = Self.allCases.first(where: { $0.persistedName == name }) else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Cannot initialize AccountType from invalid String value \(name)"
            )
        }
        self = type
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(persistedName)
    }
}
