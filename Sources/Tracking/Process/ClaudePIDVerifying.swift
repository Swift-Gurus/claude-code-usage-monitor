import Foundation

/**
 solid-name: ClaudePIDVerifying
 solid-category: abstraction
 solid-description: Contract for confirming which of the given process ids really are Claude processes.
 */
protocol ClaudePIDVerifying {
    func verifiedPIDs(among pids: [Int]) -> Set<Int>
}
