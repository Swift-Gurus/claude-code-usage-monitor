@testable import ClaudeUsageBarLib
import Testing

@Suite("Worktree name extraction")
struct WorktreeNameExtractorTests {
    private let sut = WorktreeNameExtractor(markers: [".claude-worktrees/", ".claude/worktrees/"])

    @Test("Reads the name after the CLI worktree marker")
    func cliLayout() {
        #expect(sut.worktreeName(from: "/repo/.claude/worktrees/calm-fox/Sources") == "calm-fox")
    }

    @Test("Reads the name after the desktop worktree marker")
    func desktopLayout() {
        #expect(sut.worktreeName(from: "/repo/.claude-worktrees/bold-owl") == "bold-owl")
    }

    @Test("Plain directories have no worktree name")
    func plainDirectory() {
        #expect(sut.worktreeName(from: "/repo/Sources").isEmpty)
    }

    @Test("A marker without a name has no worktree name")
    func markerWithoutName() {
        #expect(sut.worktreeName(from: "/repo/.claude/worktrees/").isEmpty)
    }
}
