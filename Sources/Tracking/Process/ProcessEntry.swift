import Foundation

/**
 solid-name: ProcessEntry
 solid-category: model
 solid-description: One line of a process listing with the process id and its command.
 */
struct ProcessEntry {
    let pid: Int
    let command: String
}
