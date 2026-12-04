@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: AccountTypeCodingTests
 solid-category: unit-test
 solid-description: Verifies account types are stored as their case name strings and that unknown strings are rejected.
 */
@Suite("AccountType coding")
struct AccountTypeCodingTests {
    private let names = ["enterprise", "proPlan", "maxPlan5", "maxPlan20"]

    @Test("Encodes every case as its case name string")
    func encodesCaseNames() throws {
        let data = try JSONEncoder().encode(AccountType.allCases)

        let encoded = try JSONDecoder().decode([String].self, from: data)

        #expect(encoded == names)
    }

    @Test("Decodes every case name string back to its case")
    func decodesCaseNames() throws {
        let data = try JSONEncoder().encode(names)

        let decoded = try JSONDecoder().decode([AccountType].self, from: data)

        #expect(decoded == AccountType.allCases)
    }

    @Test("Rejects an unknown string")
    func rejectsUnknownString() {
        let data = Data(#"["bogus"]"#.utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([AccountType].self, from: data)
        }
    }

    @Test("Rejects a name with different casing")
    func rejectsDifferentCasing() {
        let data = Data(#"["Enterprise"]"#.utf8)

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode([AccountType].self, from: data)
        }
    }

    @Test("Rejects a stored account whose plan is unknown")
    func rejectsAccountWithUnknownPlan() {
        let json = #"{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","name":"A","alias":"","claudeDir":"/c","accountType":"bogus"}"#

        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(Account.self, from: Data(json.utf8))
        }
    }
}
