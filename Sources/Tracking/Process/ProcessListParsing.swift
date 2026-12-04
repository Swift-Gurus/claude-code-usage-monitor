import Foundation

/**
 solid-name: ProcessListParsing
 solid-category: abstraction
 solid-description: Contract for turning the text output of a process listing into process entries.
 */
protocol ProcessListParsing {
    func parse(_ output: String) -> [ProcessEntry]
}
