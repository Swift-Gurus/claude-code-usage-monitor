import Foundation

/**
 solid-name: DefaultingClaudeDir
 solid-category: utility
 solid-description: Property wrapper that replaces an empty Claude directory path with the .claude folder in the home directory of the user.
 */
@propertyWrapper
public struct DefaultingClaudeDir {
    public var wrappedValue: String

    public init(wrappedValue: String) {
        self.wrappedValue = wrappedValue.isEmpty
            ? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".claude").path
            : wrappedValue
    }
}
