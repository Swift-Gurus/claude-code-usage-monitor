/**
 solid-name: DisplayMode
 solid-category: model
 solid-description: Chooses whether the app presents itself in a popover or a window.
 */
public enum DisplayMode: String, CaseIterable {
    case popover, window

    public var label: String {
        switch self {
        case .popover:
            "Popover"

        case .window:
            "Window"
        }
    }
}
