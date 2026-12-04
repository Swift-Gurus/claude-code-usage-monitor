import SwiftUI

/**
 solid-name: AppearanceMode
 solid-category: model
 solid-description: Chooses between the system, dark and light color scheme and maps it to a SwiftUI color scheme.
 */
public enum AppearanceMode: String, CaseIterable {
    case dark, light, system

    /// Explicit so the picker order does not depend on the (alphabetical) case declaration order.
    public static var allCases: [Self] {
        [.system, .dark, .light]
    }

    public var label: String {
        switch self {
        case .system:
            "System"

        case .dark:
            "Dark"

        case .light:
            "Light"
        }
    }

    public var colorScheme: ColorScheme? {
        switch self {
        case .system:
            nil

        case .dark:
            .dark

        case .light:
            .light
        }
    }
}
