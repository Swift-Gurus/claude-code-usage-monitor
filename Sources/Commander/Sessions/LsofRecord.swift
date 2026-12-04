import Foundation

/**
 solid-name: LsofRecord
 solid-category: model
 solid-description: One name reported by lsof field output together with the process ID it belongs to.
 */
struct LsofRecord {
    let pid: Int
    let name: String
}
