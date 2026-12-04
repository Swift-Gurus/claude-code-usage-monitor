import Foundation

/**
 solid-name: UsageDayDirectory
 solid-category: model
 solid-description: A date-named usage directory with its parsed day and the files it contains.
 */
struct UsageDayDirectory {
    let url: URL
    let day: Date
    let files: [URL]
}
