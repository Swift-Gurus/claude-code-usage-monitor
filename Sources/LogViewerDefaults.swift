import Foundation

/**
 solid-name: LogViewerDefaults
 solid-category: model
 solid-description: Holds the persisted log viewer defaults for expanding thinking blocks and tool details.
 */
@Observable
final class LogViewerDefaults {
    var expandThinking: Bool {
        didSet { writer.write(expandThinking, for: .expandThinking) }
    }

    var expandTools: Bool {
        didSet { writer.write(expandTools, for: .expandTools) }
    }

    private let writer: SettingsWriting

    init(reader: SettingsReading, writer: SettingsWriting) {
        self.writer = writer
        expandThinking = reader.object(for: .expandThinking) as? Bool ?? false
        expandTools = reader.object(for: .expandTools) as? Bool ?? false
    }
}
