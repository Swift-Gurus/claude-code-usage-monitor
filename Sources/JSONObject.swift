import Foundation

/**
 solid-name: JSONObject
 solid-category: model
 solid-description: Holds the fields of a decoded JSON object so that an absent object is a nil value distinct from an object without fields.
 */
struct JSONObject {
    let fields: [String: Any]

    /// The nested JSON object stored under `key`, or nil when the value is missing or is not an object.
    func object(forKey key: String) -> Self? {
        (fields[key] as? [String: Any]).map(Self.init)
    }
}
