@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("Account from Claude directory")
struct AccountClaudeDirectoryTests {
    @Test("Names the account after the folder holding the .claude directory")
    func namesAfterParentFolder() {
        let account = Account(claudeDirectory: URL(fileURLWithPath: "/Users/jane/.claude"))

        #expect(account.name == "jane")
        #expect(account.claudeDir == "/Users/jane/.claude")
        #expect(account.accountType == .enterprise)
    }

    @Test("Names the account after a custom directory")
    func namesAfterCustomDirectory() {
        let account = Account(claudeDirectory: URL(fileURLWithPath: "/work/claude-config"))

        #expect(account.name == "claude-config")
        #expect(account.claudeDir == "/work/claude-config")
    }
}
