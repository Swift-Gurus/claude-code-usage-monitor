@testable import ClaudeUsageBarLib
import Foundation
import Testing

@Suite("StatuslineInstaller")
struct StatuslineInstallerTests {
    private let directories = IsolatedTemporaryDirectoryProvider()
    private let golden = StatuslineGoldenSnippet()
    private let installer = StatuslineInstallerFactory().makeInstaller()
    private let checker = StatuslineInstallerFactory().makeInstallationChecker()

    @Test("Injects the tracking snippet after the input line of a custom script")
    func injectsAfterInputLine() throws {
        try directories.withDirectory { directory in
            let fixture = StatuslineClaudeDirFixture(directory: directory)
            try fixture.writeScriptWithSettings("#!/bin/sh\ninput=$(cat)\necho hi\n")

            let installed = installer.install(claudeDir: fixture.path)

            #expect(installed)
            #expect(try fixture.readScript() == "#!/bin/sh\ninput=$(cat)\n\n" + golden.text(usageDir: fixture.usagePath) + "\necho hi\n")
        }
    }

    @Test("Adds the input line and snippet after the shebang when the script has none")
    func injectsAfterShebang() throws {
        try directories.withDirectory { directory in
            let fixture = StatuslineClaudeDirFixture(directory: directory)
            try fixture.writeScriptWithSettings("#!/bin/sh\necho hi\n")

            #expect(installer.install(claudeDir: fixture.path))

            let expected = "#!/bin/sh\n\ninput=$(cat)\n" + golden.text(usageDir: fixture.usagePath) + "\necho hi\n"
            #expect(try fixture.readScript() == expected)
        }
    }

    @Test("Prepends the input line and snippet to a script without shebang")
    func injectsAtTop() throws {
        try directories.withDirectory { directory in
            let fixture = StatuslineClaudeDirFixture(directory: directory)
            try fixture.writeScriptWithSettings("echo hi\n")

            #expect(installer.install(claudeDir: fixture.path))

            #expect(try fixture.readScript() == "input=$(cat)\n" + golden.text(usageDir: fixture.usagePath) + "\necho hi\n")
        }
    }

    @Test("Replaces a legacy tracking block with the current snippet")
    func upgradesLegacyBlock() throws {
        try directories.withDirectory { directory in
            let fixture = StatuslineClaudeDirFixture(directory: directory)
            let legacy = "input=$(cat)\n\(golden.legacyMarker)\nold\n\(golden.endMarker)\necho hi\n"
            try fixture.writeScriptWithSettings(legacy)

            #expect(checker.isInstalled(claudeDir: fixture.path) == false)
            #expect(installer.install(claudeDir: fixture.path))

            #expect(try fixture.readScript() == "input=$(cat)\n\n" + golden.text(usageDir: fixture.usagePath) + "\necho hi\n")
            #expect(checker.isInstalled(claudeDir: fixture.path))
        }
    }

    @Test("Leaves a script that already has the current snippet untouched")
    func keepsInstalledScript() throws {
        try directories.withDirectory { directory in
            let fixture = StatuslineClaudeDirFixture(directory: directory)
            let current = "input=$(cat)\n\(golden.startMarker)\nx\n\(golden.endMarker)\n"
            try fixture.writeScriptWithSettings(current)

            #expect(installer.install(claudeDir: fixture.path))

            #expect(try fixture.readScript() == current)
        }
    }

    @Test("Installs the bundled script and registers it in the settings file")
    func installsFreshScript() throws {
        try directories.withDirectory { directory in
            let fixture = StatuslineClaudeDirFixture(directory: directory)

            #expect(checker.isInstalled(claudeDir: fixture.path) == false)
            #expect(installer.install(claudeDir: fixture.path))

            let script = try fixture.readScript()
            #expect(script.contains(golden.startMarker))
            #expect(script.contains(fixture.usagePath))
            #expect(!script.contains("$HOME/.claude/usage"))
            #expect(try fixture.readSettings() == """
            {
              "statusLine" : {
                "command" : "sh \(fixture.scriptURL.path)",
                "type" : "command"
              }
            }
            """)
            #expect(checker.isInstalled(claudeDir: fixture.path))
        }
    }

    @Test("Installs every account that is not installed yet")
    func installsAllAccounts() throws {
        try directories.withDirectory { directory in
            let first = StatuslineClaudeDirFixture(directory: directory.appendingPathComponent("a"))
            let second = StatuslineClaudeDirFixture(directory: directory.appendingPathComponent("b"))
            let accounts = [Account(name: "A", claudeDir: first.path), Account(name: "B", claudeDir: second.path)]

            #expect(installer.installAll(accounts: accounts))

            #expect(checker.isInstalled(claudeDir: first.path))
            #expect(checker.isInstalled(claudeDir: second.path))
        }
    }
}
