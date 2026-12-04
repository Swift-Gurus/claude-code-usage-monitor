import Foundation

/**
 solid-name: AccountSettings
 solid-category: model
 solid-description: Holds the persisted accounts as JSON and the account selected for the status bar.
 */
@Observable
final class AccountSettings {
    var accounts: [Account] {
        didSet {
            if let data = try? JSONEncoder().encode(accounts) {
                writer.write(data, for: .accounts)
            }
        }
    }

    /// Which account to show in status bar. nil = combined (all accounts).
    var statusBarAccountID: UUID? {
        didSet {
            if let id = statusBarAccountID {
                writer.write(id.uuidString, for: .statusBarAccountID)
            } else {
                writer.remove(.statusBarAccountID)
            }
        }
    }

    private let writer: SettingsWriting

    init(reader: SettingsReading, writer: SettingsWriting) {
        self.writer = writer
        if let accountIDStr = reader.string(for: .statusBarAccountID),
           let uuid = UUID(uuidString: accountIDStr) {
            statusBarAccountID = uuid
        } else {
            statusBarAccountID = nil
        }

        if let accountData = reader.object(for: .accounts) as? Data,
           let decoded = try? JSONDecoder().decode([Account].self, from: accountData),
           !decoded.isEmpty {
            accounts = decoded
        } else {
            accounts = [.default]
        }
    }
}
