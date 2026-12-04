@testable import ClaudeUsageBarLib
import Foundation

/**
 solid-name: SessionLogOpenerSUT
 solid-category: test-fixture
 solid-description: Prepares a session log opener whose picker, locator and builder each succeed or fail on demand.
 */
struct SessionLogOpenerSUT {
    let pickedURL = URL(fileURLWithPath: "/tmp/picked")
    let locatedFile = URL(fileURLWithPath: "/tmp/picked/session.jsonl")
    let agent = AgentInfoStub().makeAgent(pid: 7)

    func makeOpener() -> SessionLogOpener {
        makeOpener(picked: pickedURL, located: locatedFile, built: agent)
    }

    func makeOpenerWithoutPick() -> SessionLogOpener {
        makeOpener(picked: nil, located: locatedFile, built: agent)
    }

    func makeOpenerWithoutLocatedFile() -> SessionLogOpener {
        makeOpener(picked: pickedURL, located: nil, built: agent)
    }

    func makeOpenerWithoutAgent() -> SessionLogOpener {
        makeOpener(picked: pickedURL, located: locatedFile, built: nil)
    }

    private func makeOpener(picked: URL?, located: URL?, built: AgentInfo?) -> SessionLogOpener {
        SessionLogOpener(
            picker: SessionURLPickerStub(url: picked),
            locator: SessionFileLocatorStub(file: located),
            builder: SessionAgentBuilderStub(agent: built)
        )
    }
}
