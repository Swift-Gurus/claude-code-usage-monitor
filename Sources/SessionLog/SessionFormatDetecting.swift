import Foundation

/**
 solid-name: SessionFormatDetecting
 solid-category: abstraction
 solid-description: Contract for detecting whether a session file is a Claude Code or a Codex transcript.
 */
protocol SessionFormatDetecting {
    func detectFormat(of file: URL) -> StatsSessionFile.Format?
}
