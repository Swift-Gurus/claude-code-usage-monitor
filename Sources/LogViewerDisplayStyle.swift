import SwiftUI

/**
 solid-name: LogViewerDisplayStyle
 solid-category: model
 solid-stack: [swiftui]
 solid-description: Derives the log viewer header fonts and message scroll height from the display mode and visible message limit.
 */
struct LogViewerDisplayStyle {
    let settings: AppSettings

    var scrollHeight: CGFloat? {
        if settings.displayMode == .window {
            return nil
        }
        return CGFloat(settings.maxVisibleLogMessages) * 60
    }

    var navFont: Font {
        settings.displayMode == .window ? .body : .caption
    }

    var titleFont: Font {
        settings.displayMode == .window ? .title3 : .headline
    }
}
