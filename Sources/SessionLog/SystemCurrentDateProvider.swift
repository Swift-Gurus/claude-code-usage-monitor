import Foundation

/**
 solid-name: SystemCurrentDateProvider
 solid-category: service
 solid-description: Supplies the current date from the system clock.
 */
struct SystemCurrentDateProvider: CurrentDateProviding {
    func currentDate() -> Date {
        Date()
    }
}
