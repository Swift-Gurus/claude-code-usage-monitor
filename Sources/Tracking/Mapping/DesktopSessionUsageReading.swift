import Foundation

/**
 solid-name: DesktopSessionUsageReading
 solid-category: abstraction
 solid-description: Contract for reading the usage of a desktop session from its transcripts, giving zero usage when there is none.
 */
protocol DesktopSessionUsageReading {
    func usage(of session: DesktopSession) -> DesktopSessionUsage
}
