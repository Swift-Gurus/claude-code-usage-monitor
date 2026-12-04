import Foundation

/// Lets synthesized decoding accept a missing or null key for a `DefaultingList` field; a value of the wrong type still throws.
extension KeyedDecodingContainer {
    func decode<Element: Decodable>(_: DefaultingList<Element>.Type, forKey key: Key) throws -> DefaultingList<Element> {
        try DefaultingList(items: decodeIfPresent([Element].self, forKey: key) ?? [])
    }
}
