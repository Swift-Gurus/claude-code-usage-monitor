import Foundation

/**
 solid-name: StatuslineClaudeDirFixture
 solid-category: test-fixture
 solid-description: Prepares a temporary Claude directory with a settings file and statusline script and reads them back.
 */
struct StatuslineClaudeDirFixture {
    let directory: URL

    var path: String {
        directory.path
    }

    var usagePath: String {
        directory.appendingPathComponent("usage").path
    }

    var scriptURL: URL {
        directory.appendingPathComponent("statusline-command.sh")
    }

    var settingsURL: URL {
        directory.appendingPathComponent("settings.json")
    }

    func writeScript(_ content: String) throws {
        try content.write(to: scriptURL, atomically: true, encoding: .utf8)
    }

    func writeSettings(command: String) throws {
        let json = #"{"statusLine":{"type":"command","command":"\#(command)"}}"#
        try json.write(to: settingsURL, atomically: true, encoding: .utf8)
    }

    func writeScriptWithSettings(_ content: String) throws {
        try writeScript(content)
        try writeSettings(command: "sh \(scriptURL.path)")
    }

    func readScript() throws -> String {
        try String(contentsOf: scriptURL, encoding: .utf8)
    }

    func readSettings() throws -> String {
        try String(contentsOf: settingsURL, encoding: .utf8)
    }
}
