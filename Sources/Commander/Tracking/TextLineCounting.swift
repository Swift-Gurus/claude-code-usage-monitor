import Foundation

/**
 solid-name: TextLineCounting
 solid-category: abstraction
 solid-description: Contract for counting the lines of an optional text.
 */
protocol TextLineCounting {
    func lineCount(of text: String?) -> Int
}

/**
 solid-name: NewlineLineCounter
 solid-category: utility
 solid-description: Counts newline delimited lines of a text where an empty or missing text has zero lines.
 */
struct NewlineLineCounter: TextLineCounting {
    func lineCount(of text: String?) -> Int {
        guard let text, !text.isEmpty else {
            return 0
        }
        return text.components(separatedBy: "\n").count
    }
}
