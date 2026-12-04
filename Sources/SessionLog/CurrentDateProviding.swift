import Foundation

/**
 solid-name: CurrentDateProviding
 solid-category: abstraction
 solid-description: Contract for supplying the current date.
 */
protocol CurrentDateProviding {
    func currentDate() -> Date
}
