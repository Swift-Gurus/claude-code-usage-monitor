import Foundation

/**
 solid-name: DayFormatting
 solid-category: abstraction
 solid-description: Contract for formatting a date into a yyyy-MM-dd day key, injectable so consumers are not hardwired to a concrete DateFormatter.
 */
public protocol DayFormatting {
    func dayString(from date: Date) -> String
}
