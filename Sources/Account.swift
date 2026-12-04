import Foundation

/**
 solid-name: Account
 solid-category: model
 solid-description: Describes one Claude account through its name, alias, configuration directory and plan type.
 */
public struct Account: Codable, Identifiable, Equatable, Sendable {
    public static var `default`: Self {
        Self(
            name: "Default",
            claudeDir: FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent(".claude").path
        )
    }

    public var id: UUID
    public var name: String
    public var alias: String // short display label, can include emoji e.g. "🏢 Work" or "🏠 Personal"
    public var claudeDir: String // e.g. "/Users/crowea/.claude"
    public var accountType: AccountType

    /// Display label: alias if set, otherwise name.
    public var displayName: String {
        alias.isEmpty ? name : alias
    }

    public var usageDir: URL {
        URL(fileURLWithPath: claudeDir).appendingPathComponent("usage")
    }

    public var commanderDir: URL {
        usageDir.appendingPathComponent("commander")
    }

    public var projectsDir: URL {
        URL(fileURLWithPath: claudeDir).appendingPathComponent("projects")
    }

    public init(name: String, claudeDir: String, id: UUID = UUID(), alias: String = "", accountType: AccountType = .enterprise) {
        self.id = id
        self.name = name
        self.alias = alias
        self.claudeDir = claudeDir
        self.accountType = accountType
    }
}
