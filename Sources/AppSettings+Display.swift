public extension AppSettings {
    var statusBarPeriod: StatusBarPeriod {
        get { display.statusBarPeriod }
        set { display.statusBarPeriod = newValue }
    }

    /// The mode the app actually launched with (set once at init, never changes).
    var launchedDisplayMode: DisplayMode {
        display.launchedDisplayMode
    }

    var displayMode: DisplayMode {
        get { display.displayMode }
        set { display.displayMode = newValue }
    }

    /// True when the user has changed display mode but hasn't restarted yet.
    var displayModeChanged: Bool {
        display.displayModeChanged
    }

    var appearanceMode: AppearanceMode {
        get { display.appearanceMode }
        set { display.appearanceMode = newValue }
    }
}
