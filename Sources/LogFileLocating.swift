import Foundation

/**
 solid-name: LogFileLocating
 solid-category: abstraction
 solid-description: Contract for providing the location of the log file shown in the viewer.
 */
protocol LogFileLocating {
    var fileURL: URL { get }
}
