import Foundation

/**
 solid-name: DisplaySettings
 solid-category: model
 solid-description: Holds the persisted presentation settings, which are the status bar period, appearance and display mode.
 */
@Observable
final class DisplaySettings {
    var statusBarPeriod: StatusBarPeriod {
        didSet { writer.write(statusBarPeriod.rawValue, for: .statusBarPeriod) }
    }

    /// The mode the app actually launched with (set once at init, never changes).
    let launchedDisplayMode: DisplayMode

    var displayMode: DisplayMode {
        didSet { writer.write(displayMode.rawValue, for: .displayMode) }
    }

    /// True when the user has changed display mode but hasn't restarted yet.
    var displayModeChanged: Bool {
        displayMode != launchedDisplayMode
    }

    var appearanceMode: AppearanceMode {
        didSet { writer.write(appearanceMode.rawValue, for: .appearanceMode) }
    }

    private let writer: SettingsWriting

    init(reader: SettingsReading, writer: SettingsWriting) {
        self.writer = writer
        let periodRaw = reader.string(for: .statusBarPeriod) ?? ""
        statusBarPeriod = StatusBarPeriod(rawValue: periodRaw) ?? .day

        // The display mode is persisted but the app always launches in window mode.
        let mode = DisplayMode.window
        displayMode = mode
        launchedDisplayMode = mode

        let appearanceRaw = reader.string(for: .appearanceMode) ?? ""
        appearanceMode = AppearanceMode(rawValue: appearanceRaw) ?? .system
    }
}
