@testable import ClaudeUsageBarLib
import Foundation
import Testing

/**
 solid-name: ToolDataParsingTests
 solid-category: unit-test
 solid-description: Verifies that tool names and input dictionaries decode into the matching structured tool data.
 */
@Suite("Tool Data Parsing")
struct ToolDataParsingTests {
    private let sut = ToolDataParserSUT()

    @Test("Edit input keeps paths, strings and replace flag")
    func editKeepsFields() throws {
        let input = #"{"file_path":"/a","old_string":"o","new_string":"n","replace_all":true}"#

        guard case let .edit(data) = try sut.parse(name: "Edit", input: input) else {
            Issue.record("Expected edit")
            return
        }
        #expect(data.filePath == "/a")
        #expect(data.oldString == "o")
        #expect(data.newString == "n")
        #expect(data.replaceAll)
    }

    @Test("Edit input defaults missing values")
    func editDefaultsMissingValues() throws {
        guard case let .edit(data) = try sut.parse(name: "Edit", input: "{}") else {
            Issue.record("Expected edit")
            return
        }
        #expect(data.filePath.isEmpty)
        #expect(!data.replaceAll)
    }

    @Test("Write input keeps path and content")
    func writeKeepsFields() throws {
        guard case let .write(data) = try sut.parse(name: "Write", input: #"{"file_path":"/w","content":"c"}"#) else {
            Issue.record("Expected write")
            return
        }
        #expect(data.filePath == "/w")
        #expect(data.content == "c")
    }

    @Test("Read input keeps offset and limit")
    func readKeepsOffsetAndLimit() throws {
        guard case let .read(data) = try sut.parse(name: "Read", input: #"{"file_path":"/r","offset":5,"limit":10}"#) else {
            Issue.record("Expected read")
            return
        }
        #expect(data.filePath == "/r")
        #expect(data.offset == 5)
        #expect(data.limit == 10)
    }

    @Test("Bash input prefers cmd over command")
    func bashPrefersCmd() throws {
        let input = #"{"cmd":"one","command":"two","description":"d","timeout":30}"#

        guard case let .bash(data) = try sut.parse(name: "exec_command", input: input) else {
            Issue.record("Expected bash")
            return
        }
        #expect(data.command == "one")
        #expect(data.description == "d")
        #expect(data.timeout == 30)
    }

    @Test("Bash input falls back to command")
    func bashFallsBackToCommand() throws {
        guard case let .bash(data) = try sut.parse(name: "Bash", input: #"{"command":"two"}"#) else {
            Issue.record("Expected bash")
            return
        }
        #expect(data.command == "two")
        #expect(data.timeout == nil)
    }

    @Test("Grep and glob inputs keep pattern and path")
    func grepAndGlobKeepPatternAndPath() throws {
        let input = #"{"pattern":"p","path":"/x"}"#

        guard case let .grep(grep) = try sut.parse(name: "Grep", input: input),
              case let .glob(glob) = try sut.parse(name: "Glob", input: input)
        else {
            Issue.record("Expected grep and glob")
            return
        }
        #expect(grep.pattern == "p")
        #expect(grep.path == "/x")
        #expect(glob.pattern == "p")
        #expect(glob.path == "/x")
    }

    @Test("Agent input keeps description, prompt and type")
    func agentKeepsFields() throws {
        let input = #"{"description":"d","prompt":"p","subagent_type":"t"}"#

        guard case let .agent(data) = try sut.parse(name: "Agent", input: input) else {
            Issue.record("Expected agent")
            return
        }
        #expect(data.description == "d")
        #expect(data.prompt == "p")
        #expect(data.subagentType == "t")
    }

    @Test("Task inputs keep their fields")
    func taskInputsKeepFields() throws {
        let create = try sut.parse(name: "TaskCreate", input: #"{"subject":"s","description":"d","activeForm":"a"}"#)
        let update = try sut.parse(name: "TaskUpdate", input: #"{"taskId":"3","status":"done"}"#)

        guard case let .taskCreate(createData) = create, case let .taskUpdate(updateData) = update else {
            Issue.record("Expected task data")
            return
        }
        #expect(createData.subject == "s")
        #expect(createData.description == "d")
        #expect(createData.activeForm == "a")
        #expect(updateData.taskId == "3")
        #expect(updateData.status == "done")
    }

    @Test("Todo input defaults the item status to pending")
    func todoDefaultsStatus() throws {
        let input = #"{"todos":[{"content":"a","status":"done"},{"content":"b"},{}]}"#

        guard case let .todoWrite(data) = try sut.parse(name: "TodoWrite", input: input) else {
            Issue.record("Expected todo write")
            return
        }
        #expect(data.todos.map(\.content) == ["a", "b", ""])
        #expect(data.todos.map(\.status) == ["done", "pending", "pending"])
    }

    @Test("Todo input without a list has no items")
    func todoWithoutListHasNoItems() throws {
        guard case let .todoWrite(data) = try sut.parse(name: "TodoWrite", input: "{}") else {
            Issue.record("Expected todo write")
            return
        }
        #expect(data.todos.isEmpty)
    }

    @Test("Skill, web search and web fetch inputs keep their fields")
    func skillAndWebInputsKeepFields() throws {
        let skill = try sut.parse(name: "Skill", input: #"{"skill":"s","args":"a","status":"x"}"#)
        let search = try sut.parse(name: "WebSearch", input: #"{"query":"q"}"#)
        let fetch = try sut.parse(name: "WebFetch", input: #"{"url":"u","prompt":"p"}"#)

        guard case let .skill(skillData) = skill, case let .webSearch(searchData) = search, case let .webFetch(fetchData) = fetch else {
            Issue.record("Expected skill and web data")
            return
        }
        #expect(skillData.name == "s")
        #expect(skillData.arguments == "a")
        #expect(skillData.status == "x")
        #expect(searchData.query == "q")
        #expect(fetchData.url == "u")
        #expect(fetchData.prompt == "p")
    }

    @Test("Question input keeps nested options and defaults")
    func questionKeepsNestedOptions() throws {
        let input = #"{"questions":[{"question":"q","header":"h","multiSelect":true,"#
            + #""options":[{"label":"l","description":"d"},{}]},{"question":"z"}]}"#

        guard case let .askUserQuestion(data) = try sut.parse(name: "AskUserQuestion", input: input) else {
            Issue.record("Expected question")
            return
        }
        #expect(data.questions.map(\.question) == ["q", "z"])
        #expect(data.questions.map(\.header) == ["h", ""])
        #expect(data.questions.map(\.multiSelect) == [true, false])
        #expect(data.questions.first?.options.map(\.label) == ["l", ""])
        #expect(data.questions.first?.options.map(\.description) == ["d", ""])
        #expect(data.questions.last?.options.isEmpty == true)
    }

    @Test("Exit plan input keeps the plan")
    func exitPlanKeepsPlan() throws {
        guard case let .exitPlanMode(data) = try sut.parse(name: "ExitPlanMode", input: #"{"plan":"p"}"#) else {
            Issue.record("Expected exit plan")
            return
        }
        #expect(data.plan == "p")
    }

    @Test("MCP names split into server and tool with stringified input")
    func mcpNamesSplitIntoServerAndTool() throws {
        let input = #"{"s":"a","i":3,"d":1.5,"b":true,"n":[1]}"#

        guard case let .mcp(data) = try sut.parse(name: "mcp__srv_x__do__it", input: input) else {
            Issue.record("Expected mcp")
            return
        }
        #expect(data.serverName == "srv_x")
        #expect(data.toolName == "do__it")
        #expect(data.input == ["s": "a", "i": "3", "d": "1.5", "b": "1"])
    }

    @Test("Incomplete MCP names fall back to other data")
    func incompleteMCPNamesFallBackToOther() throws {
        for name in ["mcp__", "mcp__server", "mcp____tool", "mcp__server__"] {
            guard case .other = try sut.parse(name: name, input: "{}") else {
                Issue.record("Expected other for \(name)")
                return
            }
        }
    }

    @Test("Unknown tools flatten dictionary arrays into sorted lines")
    func unknownToolsFlattenDictionaryArrays() throws {
        let input = #"{"k":"v","n":2,"list":[{"b":"2","a":"1","c":3},{"z":"9"}]}"#

        guard case let .other(raw) = try sut.parse(name: "Mystery", input: input) else {
            Issue.record("Expected other")
            return
        }
        #expect(raw["k"] == "v")
        #expect(raw["n"] == "2")
        #expect(raw["list"] == "a: 1, b: 2\nz: 9")
    }
}
