/**
 solid-name: PairedHookSession
 solid-category: test-fixture
 solid-description: Names a subagent transcript together with the counts of its paired start and complete hook chips.
 */
struct PairedHookSession {
    let path: String
    let tally: HookChipTally
}
