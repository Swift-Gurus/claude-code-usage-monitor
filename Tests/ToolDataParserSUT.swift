@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: ToolDataParserSUT
 solid-category: test-fixture
 solid-description: Decodes tool input JSON through the production tool data parser.
 */
struct ToolDataParserSUT {
    func parse(name: String, input: String) throws -> ToolData {
        let object = try JSONSerialization.jsonObject(with: Data(input.utf8))
        let dictionary = try #require(object as? [String: Any])
        return ToolDataParserFactory().makeParser().parseToolData(name: name, input: dictionary)
    }
}
